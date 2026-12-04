# IMPLEMENTATION_NOTES — Baubles
## Important implementation details
- Baubles are stored in a Forge player capability (`BaublesContainer`, an `ItemStackHandler` with change flags), persisted as `Items`/`Size` NBT, cloned on death/dimension, synced per slot (`ARCHITECTURE.md` §Key design points).
- Items opt in via the `IBauble` item capability (auto-wrapped for `instanceof IBauble` at LOWEST priority) (`ARCHITECTURE.md` §1.8.9 adaptations item 3).
- 8 bauble slots (`BAUBLE_SLOTS=8`, `RING(1,2,7)`, `TRINKET(0..7)`, `SlotBauble(7)` at (96,62)); slot-count paths key off `getSlots()`/slotShift/`BAUBLE_SLOTS` (`ARCHITECTURE.md` §adaptations item 2; `ITEM-008`).
- Container = vanilla inventory + 4 armor slots + bauble column(s) + main + hotbar; shift-click routing is source logic with 1.8.9 slot math (`ARCHITECTURE.md` §Key design points).

## Target API differences (1.8.9 vs source)
- `ItemStack` has no `isEmpty()`/`EMPTY`; empty slots hold `null` (`API-002`; `PORTING_LOG.md` §M1b).
- `IInventory` has no `isEmpty()`; no `ITextComponent` (use `IChatComponent`/`ChatComponentText`) (`PORTING_LOG.md` §M1b).
- `Capability` has no `cast()`; use an unchecked `(T)` cast (`REG-013`/`ITEM-010`).
- `AttachCapabilitiesEvent` is not generic; the `.Item` sub-event's nested subscription did not fire, so subscribe to the parent and filter `instanceof Item`; `getObject()` returns the `Item`, use `getItemStack()` (`REG-012`/`ITEM-009`).
- No `ModelRegistryEvent`; bind item models at the end of preInit with `ModelLoader.setCustomModelResourceLocation` (`API-003`).
- `@ObjectHolder` injection happens AFTER preInit — look items up with `GameRegistry.findItem` inside preInit (`REG-004`).
- `.lang` files are keyed by the exact case-sensitive UPPERCASE locale filename (`API-004`).
- `GuiContainer.drawScreen` dims the background itself — do not call `drawDefaultBackground()` as well (`GUI-001`/`API-005`).
- General names: `isUseableByPlayer`, `mc.thePlayer`, `Potion.digSpeed`, `Potion.invisibility`; command renames `getName/getUsage/getAliases/execute` → `getCommandName/getCommandUsage/getCommandAliases/processCommand` (`PORTING_LOG.md` §M1b/§M2/§Command).
- Forge mod id is capital-`Forge`; dependency lookup is case-sensitive (`API-001`).
- `pack.mcmeta` `pack_format` 1 for 1.8.9; `ModelResourceLocation` package `net.minecraft.client.resources.model`; item parent `builtin/generated` (not `item/generated`) (`PORTING_LOG.md` §M1a/§M3a; `RENDERING.md`).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- `docs/core/TARGET_ENVIRONMENT.md` §2 (baseline), §4.2 (absent APIs), §4.3 (traps: `@ObjectHolder` force-load, `BlockContainer` render type, capital-`Forge`).
- `docs/core/VALIDATION_AND_TESTING.md` §2 (taxonomy), §3–§4 (build/deploy ritual).
- `docs/reference/FORGE_1.8.9.md`, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`, `docs/reference/MINECRAFT_1.8.9.md`.
- `docs/subsystems/ITEMS_AND_INVENTORY.md`, `REGISTRIES_AND_LIFECYCLE.md`, `GUI_AND_CONTAINERS.md`, `MODELS_AND_TEXTURES.md`, `EVENTS.md`, `CLIENT_SERVER_SEPARATION.md`.
- Record IDs: `API-001`, `API-002`, `API-003`, `API-004`, `API-005`, `GUI-001`, `GUI-002`, `REG-004`, `REG-012`, `REG-013`, `ITEM-008`, `ITEM-009`, `ITEM-010`.

## Port-specific workarounds (labelled as workarounds)
- (WORKAROUND) Subscribe to the parent `AttachCapabilitiesEvent` + `instanceof Item` filter instead of the nested `.Item` type — the underlying asymmetry is unresolved (`REG-012`).
- (DEVIATION, user-directed) 8 slots reusing the dropped shield-slot position (96,62); to be reverted when the offhand backport lands (`ITEM-008`).
- (Accepted loss) Silent equip/unequip; no curse lock (`FEATURES.md`).
- (Perceptional) Death-drop "distance" report was investigated: "No systematic difference exists… small-sample RNG"; no fix (`PORTING_LOG.md` §M3b investigation).
