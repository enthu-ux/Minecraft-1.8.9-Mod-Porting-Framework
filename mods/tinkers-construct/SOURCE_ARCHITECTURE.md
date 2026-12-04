# SOURCE_ARCHITECTURE — Tinkers' Construct + Mantle

> Populated from `tinkers construct\BACKPORT_STATUS.md` and the audit. Where a detail is absent it is `NOT STATED`.

## Original mod architecture
- **Tinkers' Construct** and **Mantle** are separate mods. 1.7.10 sources are `tconstruct.*` / `mantle.*`; the 1.8.9 target tree is the upstream **TCon 2 / Mantle rewrite** (`slimeknights.*`), not a 1:1 port (`BACKPORT_STATUS.md` §Source trees, lines 17–31).
- **Mantle** is the required library (1.7.10 `0.3.2`). For this backport Mantle is **embedded as source** (63 `.java`) into `TinkersConstruct-1.8.9\src\main\java\slimeknights\mantle\`, with a single `@Mod`-per-class load from one jar (§Mantle embedding, lines 202–224).
- **Architecture style:** Pulsar architecture for the armor module — `@SidedProxy ArmorProxyClient/Common` in the TinkerArmor pulse; GUI IDs 100/101/102; `TConstructAPI.PROP_NAME` assigned in pulse init (§Investigation, lines 121–124).

## Important classes and systems
**Ported (Feature 1 — "Additional inventory tab")** (§Investigation, lines 69–127):
- `client/tabs/` — TabRegistry, AbstractTab, 3 tabs (vanilla/armor/knapsack); `client/ArmorControls` (severed to GUI-open methods only).
- `armor/gui/` — ArmorExtendedGui, KnapsackGui.
- `armor/inventory/` — ArmorExtendedContainer, KnapsackContainer, SlotAccessory, **SlotArmorCopy**.
- `armor/player/` — TPlayerStats, ArmorExtended, ArmorExtendedClient, KnapsackInventory; TPlayerHandler severed to lifecycle only.
- `util/network/` (AccessoryInventoryPacket, ArmourGuiSyncPacket), `armor/network/*` (2 packets in TinkerNetwork).
- `armor/ArmorProxyCommon` (whole), `armor/ArmorProxyClient` (severed: tabs/GUI/statics only), `armor/items/Knapsack`, `armor/TinkerArmorEvents` (joinWorld sync).
- **NEW Mantle** `item/CraftingItem.java` (backported API) (§Mantle embedding, lines 204–207).
- **Fallthrough GUI handler:** unmapped IDs fall through to Mantle's TE-forwarding handler — "REQUIRED so existing 1.8.9 TE GUIs keep working" (§Investigation, lines 169–171).

**Not ported / severed** (rides with future features): keybinds, double-jump, goggles, belt, zoom; armor rendering/HUD hearts/tick handler; `toughRod` crafting recipe; `key.tarmor` (§Investigation, lines 72–100, 198; §Known Problems).

## Dependencies (required/optional/embedded; licenses)
- **Required:** Mantle — **embedded as source**, no Maven dependency in the final wiring (§Mantle embedding, lines 202–224). *(Contradiction CONFLICT-148: earlier Maven wiring text remains, then is marked SUPERSEDED.)*
- **Dev deps (1.7.10 README):** ForgeMultipart (FMP), CClib, NEI-dev (`TinkersConstruct-1.7.10\README.md`, audit §A).
- **Licenses:** Mantle README states **MIT** (`Mantle-1.7.10\README.md`, audit §A). TCon upstream README lists licence/jar-signing sections (`TinkersConstruct-1.8.9\README.md`); exact licence terms **NOT STATED** in the audit.

## Mechanics and data flow
- **Inventory-tab feature:** GUI tab buttons switch between vanilla/armor/knapsack; container/slot logic in `armor/inventory/`; player state via `TPlayerStats`/`ArmorExtended`; sync via `util/network` + `armor/network` packets.
- **Slot rendering:** `getSlotTexture` returns `ItemArmor.EMPTY_SLOT_NAMES[armorType]`, mirroring vanilla `ContainerPlayer$1`; `GuiContainer.drawSlot` draws it when empty (§Testing R4, lines 143–147, 309–316).
- **Player preview in GUI:** `drawPlayerOnGui` needs `setRenderShadow(false/true)` + `prevRotationYawHead` save/restore (§Testing, lines 148–149).
- **Potion offset:** `InventoryEffectRenderer.updateActivePotionEffects` shifts `guiLeft` by exactly **+60** with potions active (§Investigation, lines 174–177) — ported verbatim (faithful).
- **Networking:** Mantle `NetworkWrapper` / `AbstractPacket(Threadsafe)` / `GuiHandler` reused (§Investigation, lines 125–126).

## Important source locations
- Status/handoff: `tinkers construct\BACKPORT_STATUS.md`.
- 1.7.10 reference: `tinkers construct\TinkersConstruct-1.7.10\`, `tinkers construct\Mantle-1.7.10\`.
- 1.8.9 target tree: `tinkers construct\TinkersConstruct-1.8.9\` (incl. embedded `slimeknights\mantle\`).
- Audit: `staging/_audit/lp-tinkers-ae1.md` Project 2 §A–Q.
