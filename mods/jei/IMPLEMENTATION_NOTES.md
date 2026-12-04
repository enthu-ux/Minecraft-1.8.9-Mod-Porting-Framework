# IMPLEMENTATION_NOTES — JustEnoughItems (JEI)

> Mod-specific implementation detail. Universal 1.8.9/Forge facts and recipes are **referenced, not duplicated**: `docs/core/*`, `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`, `docs/subsystems/*`. Evidence: `staging/_audit/jei.md` §C/§G/§I/§K; records `BUILD-018`, `MIXIN-014`, `API-009`, `API-016`, `COMPAT-004`, `ITEM-018`.

## Important implementation details
- **Full source copy, adapt-in-place** — the port kept JEI's architecture and applied per-`API_DELTA.md` adaptations ("No refactors, no rebalance"). Two bulk-rename scripts + two fix batches + ~40 individual structural edits — `PORTING_LOG.md` header; `staging/_audit/jei.md` §I/§N.
- **Compiler trail:** `compile1.log` (99 errors) → `compile2.log` (4) → `compile3.log` (1) → `compile4.log` (1) → `compile5.log` (`BUILD SUCCESSFUL`); full `build --offline` green; reobf `jei_1.8.9-3.14.8.jar` 467 KB — `PORTING_LOG.md` §Tests; `staging/_audit/jei.md` §J.2.
- **`@Mod` bounds:** `acceptedMinecraftVersions = "[1.8.9]"`; `dependencies = "required-after:Forge@[11.15.1.2318,);"` — `staging/_audit/jei.md` §I.
- **Plugin discovery:** ASM annotation scan (`AnnotatedInstanceUtil`, `event.getAsmData()`); runtime log shows `VanillaPlugin` + `JEIInternalPlugin` registered and "Finished Starting JEI" — `staging/_audit/jei.md` §C.
- **AT is load-bearing:** covers 4 `GuiContainer` fields + 1 `GuiTextField` field + 2 private `RenderItem.renderModel` methods = 7 rules; wired via FG `accessTransformer` + `FMLAT`, cfg renamed into `META-INF/` at `processResources` — `MIXIN-014`; `BUILD-018`.
- **Channel name `"JEI"` preserved**; mod ID uppercase preserved ("1.8.9 accepts uppercase IDs") — `FEATURE_LEDGER.md` F10; `ASSUMPTIONS.md` item 6.

## Target API differences (1.8.9 vs source 1.10.2)
Mod-specific deltas actually exercised (records + `API_DELTA.md`); general facts live in `docs/reference/MINECRAFT_1.8.9.md`:
- `Item.getRegistryName()` / `Block.getRegistryName()` return **`String`**, wrap in `new ResourceLocation(...)`; fixed across 6 files (`StackHelper`, `ModIdUtil`, `CommandUtil`, `CommandUtilServer`, `ErrorUtil`, `ItemStackHelper`) — `API-009`; `fixbatch3.ps1`.
- `mcp.MethodsReturnNonnullByDefault` absent → stripped from 26 `package-info.java` — `staging/_audit/jei.md` §G.1.
- Event "getters" are public fields; **but `BackgroundDrawnEvent.mouseX/mouseY` are private** (keep getters) — `staging/_audit/jei.md` §G.2/§G.3.
- `KeyBinding.isActiveAndMatches(int)` absent → code-match helper — `staging/_audit/jei.md` §G.4.
- `NBTBase` vs `NBTTagCompound` cast fix (`StackHelper.java:396`) — `staging/_audit/jei.md` §G.6.
- `Minecraft.IS_RUNNING_ON_MAC` → `Minecraft.isRunningOnMac`; `IChatComponent.getStyle()` → `getChatStyle()`; `Property.setComment(String)` → `.comment = ...` — `staging/_audit/jei.md` §G.7/§G.8/§G.9.
- `RenderItem.renderItemAndEffectIntoGUI` 3-arg `(ItemStack,int,int)`; `GuiUtils.drawHoveringText` drops the `ItemStack` arg — `staging/_audit/jei.md` §G.10/§G.11.
- `1.9+` text/potion/mob-effect constant renames (`ITextComponent`→`IChatComponent`, `TextFormatting`→`EnumChatFormatting`, `MobEffects.*`→`Potion.*`, `SoundEvents`→string names) — record `API-016`.
- No `ItemColors`/`BlockColors`; tint via `getColorFromItemStack`/`colorMultiplier` — record `ITEM-018`; `API_DELTA.md` A15/A22.

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- Process/phases/gates: `docs/core/PORTING_WORKFLOW.md` (JEI's Phase 4 slice model cited there).
- Authority/provenance/conflicts: `docs/core/SOURCE_AUTHORITY.md` (MIT, CLEARED; conflict handling).
- Target baseline: `docs/core/TARGET_ENVIRONMENT.md` §2; AT re-derivation policy §7.
- Build/verify/deploy: `docs/core/VALIDATION_AND_TESTING.md` §3–§5 (JEI's "99→0" and jar hash are BUILD_VERIFIED examples).
- Vanilla/Forge API facts: `docs/reference/MINECRAFT_1.8.9.md` (`getRegistryName` String, event fields, tint); `docs/reference/FORGE_1.8.9.md` (unified bus, AT/FMLAT).
- Transfer/sync: `docs/subsystems/NETWORKING.md`; brewing/recipes: `docs/subsystems/ITEMS_AND_INVENTORY.md`; GUI: `docs/subsystems/GUI_AND_CONTAINERS.md`; AT: `docs/subsystems/MIXINS_AND_ACCESS_TRANSFORMERS.md`.
- Records: `BUILD-018`, `MIXIN-014`, `API-009`, `API-016`, `COMPAT-004`, `ITEM-018` (in `staging/extractions/`).

## Port-specific workarounds (labelled as workarounds)
- **(WORKAROUND / DEVIATION) Fluid capability → legacy:** `SubtypeRegistry` fluid branch falls back to `item instanceof IFluidContainerItem → getFluid()` plus `FluidContainerRegistry.getFluidForFilledItem(stack)` because 1.8.9/2318 has no fluid capability — `API_DELTA.md` A13; `staging/_audit/jei.md` §K.1/§K.2.
- **(WORKAROUND) Brewing reimplemented** on 1.8.9 metadata potions (`PotionHelper`, damage values); vanilla-only where modded triples are not enumerable — `FEATURE_LEDGER.md` F15; `PORTING_LOG.md` §Behavioral deviations item 4.
- **(WORKAROUND) `FakeClientPlayer`/`FakeClientWorld` stubs:** `isSpectator()` is abstract on `EntityPlayer` in 1.8.9 (kept abstract override, dropped `isCreative`); full `IChunkProvider` stub set with `getRenderDistanceChunks=8` — `PORTING_LOG.md` S6; `staging/_audit/jei.md` §G.12/§G.13.
- **(DEVIATION) Colours world-independent** via `getColorFromItemStack`/`colorMultiplier` — `PORTING_LOG.md` §Behavioral deviations item 6; `ITEM-018`.
- **(DEVIATION) Keybind Ctrl modifiers lost** (Ctrl+O / Ctrl+F become plain O/F) — `API_DELTA.md` A07.
- **(DEVIATION) Tooltip ignores `ItemStack`**; **no model-override handling**; **potion-shift overlay suppression dropped**; **tipped-arrow content dropped** — `PORTING_LOG.md` §Behavioral deviations items 2/3/8/9.
- **(TODO) MP transfer/cheat paths unverified** — `PORTING_LOG.md` §Remaining.
