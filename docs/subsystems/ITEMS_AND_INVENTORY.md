# ITEMS_AND_INVENTORY
### Subsystem: item behaviour, inventory/equipment, and the offhand backport

- **Owns:** item/inventory/equipment recipe beyond plain item registration. **Facts** from `MINECRAFT_1.8.9.md` §1/§4.
- **Evidence:** `staging/extractions/09_items_inventory_equipment.md` (`ITEM-*`); mod specifics in `staging/04_MOD_SPECIFIC_KNOWLEDGE.md`.
- **Rule:** offhand/Baubles are **mod-specific** deviances; do not promote them universally without evidence.

## 1. Item held/display

- Explicit `display` required; canonical numbers in `MINECRAFT_1.8.9.md` §4 / `MODELS_AND_TEXTURES.md` (`MODEL-018`).
- 3D ItemBlock needs roll 170 for asymmetric geometry; render type `3` (`RENDER-014`, `ITEM-014/015`).
- `RenderItem` overwrites baked vertex colour → use a coloured/tinted quad (`ITEM-011`).

## 2. Tinting

- No `ItemColors`/`BlockColors`; override `getColorFromItemStack` (negative = none) and `Block.colorMultiplier` (`ITEM-018`).
- Armour: `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally; return negative for "no tint" (`ITEM-012`).

## 3. Item NBT / empty slots

- No `isEmpty()`/`EMPTY`; `null` = empty; `stackTagCompound` private (`API-002/011`, `ITEM-013`).
- `ItemStackHandler` NBT keys `"Items"`/`"Size"`; null-guard reads (`ITEM-013`).

## 4. Inventory / equipment (porting a 1.9+ inventory feature — offhand case study)

These are **mod-specific** patterns (offhand backport), recorded as the worked example:

| Pattern | Detail | Record |
|---|---|---|
| Additive storage, not unified index | Keep `InventoryPlayer.getSizeInventory()` at 40; add the offhand outside the index space (`@Unique ItemStack[] offHandInventory = new ItemStack[1]` + access API). | `ITEM-001` |
| Armor math blocks a unified index | `ContainerPlayer` derives armor slots from `getSizeInventory()-1-k`; appending a slot shifts them. | `ITEM-002` |
| NBT slot id | 1.9 serialises offhand to slot **150**, written `(byte)(k+150)` → stored as **−106**. Inject into `writeToNBT`/`readFromNBT`. | `ITEM-003` |
| Lifecycle injections | Inject `dropAllItems`, `copyInventory`, `clear` to include the offhand. | `ITEM-004` |
| GUI slot | `Slot(wrapper,0,77,62)` at container index 45; the 1.8.9 jar lacks the shield sprite → override the inventory texture. | `ITEM-005`, `GUI-007` |
| Rendering | Mirror the vanilla right-hand chain and pre-set `heldItemLeft=1`; first-person placement residual is `PARTIALLY_VERIFIED`. | `ITEM-006` |
| Coverage gaps | `storeItemStack` pickup-merge and pickup animation deferred. | `ITEM-007` |

## 5. Baubles (mod-specific deviation)

- 8th slot added, reusing the offhand/shield position `(96,62)`; **user-directed temporary deviation**, API additive only (`ITEM-008`, `ITEM-010`).
- Capability attach uses the parent-event workaround (`ITEM-009`, `REG-012`); mechanism `UNRESOLVED`.

## 6. Verification

- `ITEM-001/003/005` → `USER` (offhand M2/M4 user-verified).
- `ITEM-006` → `PARTIALLY_VERIFIED` (third-person fixed; first-person residual).
- `ITEM-008` → `USER` (user-directed).
- `ITEM-009` → `PARTIALLY_VERIFIED` (mechanism unresolved).

## 7. Missing verification

- Offhand first-person placement root cause (`ITEM-006`) — `UNRESOLVED`.
- Offhand pickup-merge (`ITEM-007`) — `UNVERIFIED`.
- `copyInventory` clone — code-equivalence only.

## 8. References

- `docs/reference/MINECRAFT_1.8.9.md` §1, §4.
- `docs/subsystems/BLOCKS_AND_ITEMS.md`, `MODELS_AND_TEXTURES.md`, `GUI_AND_CONTAINERS.md`, `ENERGY_AND_CAPABILITIES.md`.
- `staging/extractions/09_items_inventory_equipment.md`; `staging/04_MOD_SPECIFIC_KNOWLEDGE.md` (`mods/offhand`, `mods/baubles`).
