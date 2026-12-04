# IMPLEMENTATION_NOTES — OpenBlocks
## Important implementation details
- No OpenModsLib port; per-feature local equivalents (local re-port of `openmods.*` GUI/sync/inventory/RPC under the same package names) (`KNOWN_ISSUES.md` #1; `staging/_audit/openblocks.md` §C).
- Copy pure-Java lib pieces verbatim where possible: `DisplayListWrapper`, `Vario`/`IVarioController`, `openmods.utils.Diagonal` (`ARCHITECTURE.md` §Hang Glider/§Tank).
- Native 1.8.9 mechanisms preferred: `ISmartBlockModel`/`ISmartItemModel`/`IPerspectiveAwareModel`; `S35PacketUpdateTileEntity` sync; old `IFluidHandler` + `FluidContainerRegistry` (no fluid caps); item-handler caps exist (`ARCHITECTURE.md` Tank/AutoEnchant/Hopper).
- Fan exception: rendering is taken from OpenBlocks 1.8.X (user-authorized, fan-only exception to the no-1.8-branches rule) (`ARCHITECTURE.md` §Fan; CONFLICT-099).
- Deliberate deviations (user-requested): unstackable glider (`setMaxStackSize(1)`); Elevator basic-only white single-color, no XP (`ARCHITECTURE.md` §Hang Glider/§Elevator).
- Formula engine swap: `info.openmods.calc` unavailable → JDK8 Nashorn with inline fallback (`ARCHITECTURE.md` §Last Stand enchantment).

## Target API differences (1.8.9 vs source)
- Item models register in preInit because the first bake runs in `Minecraft.startGame` before mod `init()` (`API-003`; `MODEL-020`).
- `models/item/generated.json` does not exist in 1.8.9; use `"parent": "builtin/generated"`; `block/block` parent absent; `builtin/entity` for hidden/TE models; blockstates resolve under `models/block/` and cannot serve item models (`ARCHITECTURE.md` §Hang Glider/§Auto Anvil; `MODEL-002`/`MODEL-003`; `RENDER-017`).
- `BlockContainer.getRenderType()` returns `-1` (INVISIBLE); override to `3` (MODEL); `2` is the legacy chest/TESR path (`RENDER-002`).
- TESR-only blocks ship no blockstate; `builtin/entity` routes TEISR; add a particle-carrier blockstate where break particles are required (`RENDER-003`).
- `isGlobalRenderer()` does not exist → global rendering via `RenderWorldLastEvent` (`RENDER-016`; `TE-003`).
- Lazily-baked model textures bypass the blockstate bake → register at `TextureStitchEvent.Pre`; never register the same texture twice (`RENDER-019`; `MODEL-011`/`MODEL-014`).
- 1.8.9 ITEM vertex format has a 5th `PADDING_1B` element; `UnpackedBakedQuad.Builder` throws "not enough data" if omitted (`ARCHITECTURE.md` §Tank; `RENDER-008`).
- `addCollisionBoxesToList` adds `getCollisionBoundingBox` with no offset; `setBlockBoundsBasedOnState`; `hasWorldObj()` replaces `hasWorld()`; `getLockableContainer` replaces `getContainer` (`TE-006`).
- `addShapelessRecipe` accepts ItemStack/Item/Block only — no ore-dict strings (`ARCHITECTURE.md` §Sponge).
- Absent on 1.8.9: `EnumHand`/off-hand, `IItemPropertyGetter`, `IStateItem`, `MovementInputUpdateEvent`, `CommandBase.convertArgToBlockState`, fluid capabilities, `Rarity`, `getArmorInventoryList`, `isInCreativeTab`, `ITextureAtlasSprite.setTexture`, `ISmartItemModel.getFormat` (`ARCHITECTURE.md`; `docs/core/TARGET_ENVIRONMENT.md` §4.2).
- No `SoundEvent` registry pre-1.9 → string ids via `playSoundEffect` + `sounds.json`; enchantment model uses numeric-ID ctor, no `Rarity`/slots; Last Stand ID 180 (`ARCHITECTURE.md` §Anvil/Elevator/Slimalyzer/§Last Stand).
- Vanilla 1.8.9 misspells `displayAllReleventItems` (fixed in 1.9+) and `LivingHurtEvent.ammount`; production stack frames carry SRG names (e.g. `drawEntityOnScreen` = `func_147046_a`) (`ARCHITECTURE.md` §Last Stand; `PORTING_LOG.md` doll ROOT CAUSE).
- 1.12.2 wraps every display transform in `blockCenterToCorner` (absent on 1.8.9) → 1.12.2 display numbers cannot transfer literally (`ARCHITECTURE.md` §Hang Glider; `RENDER-018`).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- `docs/core/TARGET_ENVIRONMENT.md` §2 (baseline), §4.2 (absent APIs), §4.3 (traps), §6 (OpenBlocks build-1722 deviation).
- `docs/core/VALIDATION_AND_TESTING.md` §2 (taxonomy), §5 (testing levels).
- `docs/reference/FORGE_1.8.9.md`, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`, `docs/reference/MINECRAFT_1.8.9.md`.
- `docs/subsystems/RENDERING.md`, `MODELS_AND_TEXTURES.md`, `TILE_ENTITIES_AND_DATA.md`, `GUI_AND_CONTAINERS.md`, `NETWORKING.md`, `ENERGY_AND_CAPABILITIES.md`, `COMPATIBILITY.md`, `CLIENT_SERVER_SEPARATION.md`.
- Record IDs: `RENDER-002`, `RENDER-003`, `RENDER-016`, `RENDER-019`, `TE-003`, `TE-006`, `TE-011`, `TE-013`, `API-003`, `MODEL-024`.

## Port-specific workarounds (labelled as workarounds)
- (WORKAROUND) Tank survival drop: override `harvestBlock` to stash the live TE's tank NBT and prefer it in `getDrops` (root cause of the empty drop is unknown statically) (`TE-011`).
- (WORKAROUND/EXCEPTION) Fan render path uses the 1.8.X Techne/TESR approach (user-authorized exception) (`ARCHITECTURE.md` §Fan; CONFLICT-099).
- (WORKAROUND) `RenderWorldLastEvent` instead of a global TESR for effects that must ignore frustum membership (`RENDER-016`).
- (Retired/ignored) The old `#inventory`-breaks-file-lookup theory was disproven ("Do NOT retry form-swapping") (`MODEL-024`; CONFLICT-098).
