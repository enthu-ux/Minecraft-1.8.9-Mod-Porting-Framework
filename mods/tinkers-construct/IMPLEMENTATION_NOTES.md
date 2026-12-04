# IMPLEMENTATION_NOTES — Tinkers' Construct + Mantle

> Only Feature 1 (inventory tab) has implementation notes. Everything else is unported.

## Important implementation details
- **Build:** ForgeGradle 2.1-SNAPSHOT, Gradle wrapper 2.7, JDK 8 Temurin (§Project lines 9–11; §Build lines 296–297). `gradlew build` **SUCCESSFUL after 8 compile errors**, each traced to a real 1.8.9 API difference and fixed with actual behaviour (§Build lines 286–288).
- **Build artifact (cited):** `TinkersConstruct-1.8.9/build/libs/TConstruct-1.8.9-2.2.1.DEV.5cb9d67.jar` (§Build line 290); one subsequent compile error fixed (line 294).
- **Mantle embedding:** 63 `.java` copied into `slimeknights\mantle\`; single `@Mod`-per-class; standalone build; GitHub publish (§Mantle embedding).
- **Pulsar architecture:** `@SidedProxy` ArmorProxyClient/Common; GUI IDs 100/101/102 (§Investigation lines 121–124).
- **Severed content** listed in `PORTING_PLAN.md`.
- **`mcmod.info`:** multi-entry array (§Investigation, lines 208–210) — general Forge reference.

## Target API differences (1.8.9 vs source 1.7.10)
From `BACKPORT_STATUS.md` §Investigation / §Testing; record IDs where assigned. General mapping in `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §B.3.
- `IInventory` extends `IWorldNameable`; `getStackInSlotOnClosing`→`removeStackFromSlot`; `open/closeInventory(EntityPlayer)`; `getInventoryName`→`getName`; add `getDisplayName` (lines 134–138).
- Slot background: `getSlotTexture` returning `ItemArmor.EMPTY_SLOT_NAMES[armorType]`, mirroring `ContainerPlayer$1`; `GuiContainer.drawSlot` (lines 143–147, 309–316).
- `new RenderItem()`→`mc.getRenderItem()`; `mc.fontRenderer`→`mc.fontRendererObj` (lines 141–142).
- **GL must go through `GlStateManager`** (never raw `GL11`/`GL12`) because 1.8.9 caches GL state (lines 150–164) — record **`RENDER-006`**.
- `drawPlayerOnGui` needs `setRenderShadow(false/true)` + `prevRotationYawHead` save/restore; `RenderManager.instance`→`getRenderManager`; `playerViewY`→`setPlayerViewY`; `yOffset`→`getEyeHeight` (lines 148–149, 162–164).
- `InventoryEffectRenderer.updateActivePotionEffects` shifts `guiLeft` by exactly **+60** with potions active (lines 174–177).
- Item model registration: `registerItemModels()` via `ModelLoader`, "inventory" variant, JSON carries texture (lines 130–132).
- `setMaxDurability`→`setMaxDamage` (line 130).
- `func_146097_a(stack,true,false)`→`dropItem(...)`; `getCommandSenderName()`→`getName()` (lines 139–140).
- Old 1.7.10 `getBackgroundIconIndex`/`func_94602_b` removed (lines 143–147) — this removal caused the round-4 ghost-icon bug (see `KNOWN_ISSUES.md`).
- Asset domain `tinker`→`tconstruct`, but the knapsack item texture keeps the `tinker` domain (lines 165–167); lang key `item.tconstruct.storage.knapsack.name` (1.7.10) vs `item.tconstruct.knapsack.knapsack.name` (1.8.9) (lines 115–118).
- `renderType == 2` chest path: `LayerHeldItem` applies an extra 0.375 scale — the general rule is record `ITEM-015` (`staging/extractions/09_items_inventory_equipment.md`).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
Refer to, do not duplicate:
- `docs/core/TARGET_ENVIRONMENT.md` — baseline + GL/TESR/client-only facts (note this mod's Forge 1761/1722 deviation, §6).
- `docs/core/VALIDATION_AND_TESTING.md` — labels and build/deploy ritual.
- `docs/subsystems/RENDERING.md` (record `RENDER-006`, GlStateManager), `GUI_AND_CONTAINERS.md` (drawSlot, tabs, potion offset), `ITEMS_AND_INVENTORY.md` (IInventory/armor slots), `MODELS_AND_TEXTURES.md` (record `MODEL-014` — registering the same texture twice orphans a sprite), `EVENTS.md`, `CLIENT_SERVER_SEPARATION.md`.
- `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`.
- Extraction IDs: `RENDER-006`, `MODEL-014`, `ITEM-015`, `TE-019` (worldObj protected), `REG-009`.

## Port-specific workarounds (labelled as workarounds)
- **Severing** (dropping/reducing code so unported content compiles) is a labelled, user-approved scope device, not a fix (§Current Feature lines 40–42).
- **`SlotArmorCopy.getSlotTexture`** mirrors vanilla `ContainerPlayer$1` to replace the removed `getBackgroundIconIndex` override — a faithful re-implementation (R4, lines 309–316). Status: **UNVERIFIED**.
- **Mantle embedding as source** — labelled a deviation from a Maven dependency; its supersession is **CONFLICT-148** (unresolved).
- The **TinkerArmor pulse fallthrough GUI handler** is required (not a workaround) so Mantle TE GUIs keep working (§Investigation lines 169–171).
