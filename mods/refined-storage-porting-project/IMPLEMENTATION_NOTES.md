# IMPLEMENTATION_NOTES — Refined Storage (Tree B)

## Important implementation details
- Registration adaptation: explicit `name` passed to `GameRegistry.registerBlock(block, null, name)` / `registerItem(name, RS.ID)`; mod-id prefixing keeps names stable (audit §I; `ARCHITECTURE.md` point 1; `REG-015`).
- BlockState adaptation: `getStateProperties()` list accumulation; disk drive/manipulator use `ExtendedBlockState` + mod-local `PropertyObject` (audit §I point 2).
- Energy adaptation: `energy.EnergyStorageAdv` (own fields, same CoFH math) + RF 1.8 `IEnergyHandler` (tiles) / `IEnergyContainerItem` (items) (audit §I point 3).
- Fluid adaptation: classic side-aware `IFluidHandler` delegating to `tankReader`/`tankWriter` (audit §I point 4, §K.32).
- Sync adaptation: mod-local `tile.data` interfaces (same wire encoding as the source's `DataSerializer`s) (audit §I point 5).
- Container adaptation: open hooked in `GuiHandler.getServerGuiElement`, close in `ContainerBase.onContainerClosed`; tick listener on FML+Forge buses (audit §I point 6).
- Rendering: pass-through shells initially; Slice 5 adds TRSR baked models, smart models and TESR fullbright, using a `_smart` blockstate split (`disk_drive_smart`/`disk_manipulator_smart`) (audit §C, §G; `MODEL-024`).
- 30 packets carry the network traffic (audit §K.30).

## Target API differences (1.8.9 vs source 1.11.2)
Universal facts are owned by `docs/subsystems/*` / `docs/reference/*`; only RS-specific applications are recorded here. Citing audit §K:
- No `net.minecraftforge.energy` package (no `CapabilityEnergy`) → mod-local storage + RF bridge (`ENERGY-002`). Reference: `docs/subsystems/ENERGY_AND_CAPABILITIES.md`.
- No `forge.fluids.capability.*` → classic `IFluidHandler`/`IFluidTank` (audit §K.10).
- `CapabilityItemHandler` on 1.8.9 only registers the capability, never attaches it to players → `new PlayerMainInvWrapper(player.inventory)` (audit §K.16; `GUI-006`).
- `SlotItemHandler` reads its item-handler field directly on 1.8.9; overriding `getItemHandler()` has no effect, so all six slot ops must be overridden (`GUI-008`; audit §K.18).
- `IModel.bake` on 1.8.9 returns `IFlexibleBakedModel`, not `IBakedModel` (`MODEL-023`; audit §K.4).
- `ModelBakery.registerItemVariants` is REQUIRED for every mesh-returnable MRL, else missingno (`MODEL-021`; audit §K.5).
- A custom `StateMap` suppresses the blockstate `inventory` variant, leaving block-backed items missingno (`MODEL-022`; audit §K.6 — mechanism conceptual only).
- Chunk packets carry only `writeToNBT`; the S35 handler applies tile data but never marks for re-render → persist derived state + `markBlockRangeForRenderUpdate` (`TE-005`, `NET-009`; audit §K.7/8).
- `ItemStack.isEmpty()`/`ItemStack.EMPTY` absent; `RSUtils.isEmpty/transformNullToEmpty/transformEmptyToNull` carry null semantics; the allowlist script that replaced `.isEmpty()` misfired on qualified calls (`API-002`; audit §K.41; `staging/extractions/12_vanilla_api_traps.md`).
- Forge 1.8.9 bakes forge-blockstate variants under alphabetically-sorted keys; MRL matching is string-exact (audit §K.3).
- JEI 2.x deltas vs 4.x source: categories+handlers on `IModRegistry` (no `IRecipeCategoryRegistration`); `RecipeHandlerSolderer` maps via `IRecipeHandler`; transfer handlers carry their own uid; `getAllIngredients().get(0)`; modid `JEI` (1.8.9 uppercase); `after:JEI` load order (`COMPAT-004`; audit §K.28).
- Vanilla data structures absent on 1.8.9 that must be substituted: `NonNullList`, `ItemStack.EMPTY`, `EnumHand`/off-hand, `ActionResult`/`EnumActionResult`, `ITextComponent`/`TextFormatting`, `SoundEvents`, `ItemColors`, `ItemOverrideList`, `KeyConflictContext.GUI`, `PlayerContainerEvent`, `BlockStateContainer`, `SPacketUpdateTileEntity` (`API_DELTA.md` C1/C4; audit §K.11).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- Verification labels, build/reobf/deploy ritual, testing levels: `docs/core/VALIDATION_AND_TESTING.md`.
- Source vs target authority; competing-source policy (A vs B): `docs/core/SOURCE_AUTHORITY.md`.
- Registration/lifecycle/side safety: `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md`, `docs/subsystems/CLIENT_SERVER_SEPARATION.md`.
- Rendering / baked-vs-TESR / smart models: `docs/subsystems/RENDERING.md`, `docs/subsystems/MODELS_AND_TEXTURES.md`.
- Networking & sync: `docs/subsystems/NETWORKING.md`, `docs/subsystems/TILE_ENTITIES_AND_DATA.md`.
- Energy/capabilities/RF bridge: `docs/subsystems/ENERGY_AND_CAPABILITIES.md`.
- GUI/containers/slots: `docs/subsystems/GUI_AND_CONTAINERS.md`.
- Mod integration: `docs/subsystems/COMPATIBILITY.md`.
- Common migration traps: `docs/subsystems/COMMON_MIGRATION_PROBLEMS.md`.
- 1.8.9 API facts: `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`.

## Port-specific workarounds (labelled as workarounds)
- **Workaround:** `EnergyStorageAdv` fully decoupled from cofh classes (own fields, same math) to survive Actually Additions' newer RF copy winning the classpath (`ENERGY-003`; audit §K.24).
- **Workaround:** declare `IEnergyHandler`, `IEnergyReceiver` and `IEnergyProvider` on `TileController`/`TilePortableGrid` because the winning RF copy inverts the hierarchy (`ENERGY-004`; audit §K.25).
- **Workaround:** wrap the player inventory with `PlayerMainInvWrapper` for grid shift-pull because the item-handler capability is never attached to players on 1.8.9 (`GUI-006`; audit §K.16).
- **Workaround:** persist freshly-computed disk state in `write()`/`read()` and force a re-render from `onDataPacket` because chunk packets carry only `writeToNBT` and S35 does not re-render (`TE-005`, `NET-009`).
- **Workaround:** `_smart` blockstate split to make a custom loader `accepts()` match Forge's `block/`-prefixed location (`MODEL-024`; audit §G).
- **Workaround (build hygiene):** reobf iron gate — clean + full build, explicit `gradlew reobfJar`, boot test, explicit reobf again, byte-scan twice, deploy with no Gradle task between; driven by 4 documented reobf incidents (`BUILD-002..007`; audit §M.1, §N.1).
- **Workaround:** delete `build/sources` + `build/classes` before `compileJava` because FG 2.1 does not reliably re-sync `src` → `build/sources` (`BUILD-007`).
