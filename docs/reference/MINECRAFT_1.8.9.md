# MINECRAFT_1.8.9
### Vanilla Minecraft 1.8.9 technical reference (authority rank 2)

- **Target:** Minecraft 1.8.9, Forge 11.15.1.2318, MCP `stable_22`, JDK 8.
- **Authority:** verified target environment (`docs/core/SOURCE_AUTHORITY.md`). This file owns **vanilla** engine/API facts. Forge-only APIs live in `FORGE_1.8.9.md`; how to *discover/confirm* a symbol is in `MAPPINGS_AND_API_DISCOVERY.md`.
- **Evidence:** record IDs in `staging/extractions/`. Verification labels follow `docs/core/VALIDATION_AND_TESTING.md`.
- **Rule:** a fact is only listed here with a source reference; missing verification is flagged `UNVERIFIED`/`UNRESOLVED`. Nothing is invented.
- **Scope:** vanilla internals only. Implementation recipes → `docs/subsystems/*`.

**Verification shorthand:** `[V]` = verified against target sources/`javap` (per cited record); `BUILD` = compile/reobf evidence; `USER` = user-attested runtime; `PARTIALLY_VERIFIED` = some conditions; `UNRESOLVED` = not established.

---

## 1. Item / ItemStack

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| No `ItemStack.isEmpty()` / `EMPTY` / `NonNullList` | These are 1.9+. Empty slots are `null`; size is the public `int stackSize`. Test `stack == null \|\| stack.stackSize <= 0`; store/return `null` for empty. | `API-002`, `ITEM-013` | `[V]` |
| `ItemStack.stackTagCompound` is **private** | Use `hasTagCompound()` / `getTagCompound()` / `setTagCompound()` / `setTagInfo()`. | `API-011` | `[V]` |
| `Item.getRegistryName()` / `Block.getRegistryName()` return **`String`** | Not `ResourceLocation`. Wrap with `new ResourceLocation(getRegistryName())`. | `API-009` | `[V]` |
| Item NBT keys for `ItemStackHandler` | `"Items"` / `"Size"`; treat `null` as empty; null-guard every slot read. | `ITEM-013` | `[V]` |
| `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally | Only a **negative** return means "no tint"; otherwise the armour colour is applied. | `ITEM-012` | `PARTIALLY_VERIFIED` (fix recorded; user retest pending) |
| No `ItemColors` / `BlockColors` registries | 1.9+. Item tint = `Item.getColorFromItemStack(stack, tintIndex)` (negative = none); block tint = `Block.colorMultiplier(World, BlockPos, int)`. | `ITEM-018` | `[V]` |
| `RenderItem` overwrites baked vertex colours | `RenderItem.renderQuads` applies `LightUtil.renderQuadColor`; baked per-vertex colour is lost/double-darkened. Preserve via `setQuadColored()`/`IColoredBakedQuad`, or supply shade through the tint index. | `ITEM-011`, `ITEM-016` | `USER`/`PARTIALLY_VERIFIED` |
| Item model per-meta cache | `ItemModelMesher`'s per-meta cache is consulted before the mesh, so registering only meta 0 pins that sprite for all metas; register every meta/variant. A damageable item collapses meta (`getMetadata` → 0). | `ITEM-017` | `[V]` |

## 2. Block state, models, and textures (engine rules)

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| A model may not declare both `parent` and `elements` | `ModelBlock.Deserializer` throws `JsonParseException: ... found both`. Geometry = `elements` only; variant/texture children = `parent` only. | `MODEL-001`, `RENDER-017` | `[V]` |
| Flat items use `"parent": "builtin/generated"` | `item/generated` / `item/handheld` do **not exist** in the 1.8.9 client jar (515 item JSONs, no `generated` parent). | `MODEL-002` | `[V]` |
| Cubes use `"parent": "block/cube"` | `block/block` and bare `cube` do not exist. | `MODEL-003` | `[V]` |
| Sub-cube item models are elements-only (no parent) | With explicit `display` (otherwise identity transform, full-size in hand). | `MODEL-004` | `[V]` |
| Blockstate `"model"` refs are relative to `models/block/` | `ForgeBlockStateV1.Variant.Deserializer#getBlockLocation` prepends `block/`; writing it explicitly yields `models/block/block/...`. Model `"parent"` is a full path. | `MODEL-005` | `[V]` |
| Blockstate must enumerate every active variant combination | A missing combination bakes no model. | `MODEL-006` | `[V]` |
| Bake is keyed by the **blockstate** `ModelResourceLocation` | Not the model file; a wrong registry-name string silently installs nothing. `registerItemVariants` is required for every mesh-returnable MRL. | `MODEL-007`, `MODEL-021`, `RENDER-005` | `[V]`/`PARTIALLY_VERIFIED` |
| `IModel.bake` returns `IFlexibleBakedModel` | Not `IBakedModel`. | `MODEL-023` | `PARTIALLY_VERIFIED` |
| 1.8.9 has one stitched atlas for blocks **and** items | `getTextureType()` is gone. Textures referenced only by lazily-baked models are **not** auto-stitched; register them on `TextureStitchEvent.Pre` (`TextureMap.registerSprite`). | `MODEL-011`, `RENDER-019` | `[V]` |
| Registering the same file twice orphans the first sprite | `registerSprite` caches by location **string** but looks up by location **object**; share one sprite per file. | `MODEL-014` | `[V]` |
| Atlas rejects non-square / invalid textures | Square sprites expected; a height≠width strip must ship a `.png.mcmeta` (`{"animation":{}}`). | `MODEL-012`, `MODEL-013`, `RENDER-022` | `[V]` |
| `missingno` = case/domain/path mismatch | Resource lookup in jars is case-sensitive; asset domain must equal the lowercased mod id (`assets/<modid>/`). | `MODEL-010` | `[V]` |
| `"scale"` must be a JsonArray | A scalar `0.55` (1.9+ form) fails. | `MODEL-019` | `[V]` |
| Fork fluid `custom` data needs `"forge_marker": 1` | Without it the vanilla parser drops `custom` (all fluids become water). | `MODEL-015` | `[V]` |
| JSON parsing | Rejects a UTF-8 BOM and locale comma decimals; use invariant-culture, BOM-free output and explicit `uv` where geometry needs it. | `MODEL-026` | `[V]` |

## 3. Rendering, TESR, and block render types

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| `BlockContainer.getRenderType()` defaults to `-1` (INVISIBLE) | `BlockRendererDispatcher.renderBlock` only renders the baked model when `getRenderType() == 3`. Override to `3` for a normal baked block. | `RENDER-002` | `[V]` (`javap`: `iconst_m1`) |
| Static geometry → baked; dynamic/neighbour geometry → TESR or smart model | 1.8.9 removed `ISimpleBlockRenderingHandler`, `IItemRenderer`, per-feature `renderId*`. | `RENDER-001`, `RENDER-004` | `[V]` |
| TESR-only blocks (`renderType == 2`) ship no blockstate | They follow the vanilla `chest`/`builtin/entity` routing; do not invent a normal blockstate. A particle-carrier blockstate is needed only where break/sprint particles are required. | `RENDER-003` | `[V]` |
| `FastTESR` exists in 1.8.9 with `(…, WorldRenderer)` signature | Mechanical port from `BufferBuilder`; API `pos/color/tex/lightmap/endVertex/setTranslation` verified. | `RENDER-007` | `[V]` |
| BLOCK quads: `POSITION, COLOR, TEX, LIGHTMAP` — **no NORMAL** | Calling `.normal()` overwrites POSITION. ITEM quads add `NORMAL` + `PADDING_1B` (no LIGHTMAP). Emit every required element or `UnpackedBakedQuad.Builder` fails. | `RENDER-008` | `[V]` |
| `FaceBakery` diffuse values | DOWN `0.5`, UP `1.0`, N/S `0.8`, W/E `0.6`. 1.8.9 has **no per-quad diffuse opt-out**. | `RENDER-009`, `ITEM-016` | `[V]` |
| Opaque TESR cells store 0 light | `getMixedBrightnessForBlock` is always black; light per-face from the neighbour cell (baked rule). Non-opaque cells (e.g. cables) hold real light. | `RENDER-010` | `[V]` |
| `GlStateManager` | The TESR pass runs with entity GL lighting ON while BLOCK quads expect it OFF; restore GL state around each batch (`disableLighting` + alpha cutout). Do not port newer-version GL code blindly. | `RENDER-006` | `[V]` engine; caching cause `UNRESOLVED` |
| Entity renderers: `RenderingRegistry.registerEntityRenderingHandler(Class, IRenderFactory)` | Factories must be registered during client preInit (`RenderManager` consumes the map in its constructor). | `RENDER-013` | `[V]` |
| Third-person held items render inside `RendererLivingEntity` with `scale(-1,-1,1)` | An asymmetric full block needs roll **170** to appear upright (vanilla `dirt.json`/spike parity); a vertically symmetric model uses roll 0. Geometry-specific — not a universal number. | `RENDER-014`, `ITEM-014` | `USER` |
| `LayerHeldItem` applies an extra `0.375` scale to `renderType == 2` ItemBlocks | Do not double-apply. Correct render type for a machine block is `3`. | `ITEM-015` | `[V]` |
| TESR renders a frame late during chunk-mesh rebuild | F3+A flicker; unfixable in a TESR — move the overlay into the chunk pipeline (`ISmartBlockModel` over `ExtendedBlockState`). | `RENDER-021` | `USER` |
| Render layers | `SOLID` opaque, `CUTOUT` cutout, `TRANSLUCENT` blending; set via `getBlockLayer()`. Baked JSON has no per-layer alpha — bake alpha into PNGs. | `RENDER-015` | `USER` |
| `uvLocked=false` + half-texel UV inset; `"ao": false` | Atlas-edge bleed for tightly packed sprites; crossed plant quads need `ao:false`. Workaround. | `MODEL-025` | `PARTIALLY_VERIFIED` |

## 4. Block/ITEMS rendering transform (`display`)

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| `builtin/generated` carries no implicit hand transforms | Vanilla flat items ship an explicit `display` block. | `MODEL-018`, `RENDER-018` | `[V]` |
| Canonical flat-item display numbers (from `assets/minecraft/models/item/iron_ingot.json`) | `thirdperson`: rotation `[-90,0,0]`, translation `[0,1,-3]`, scale `0.55`; `firstperson`: `[0,-135,25]` / `[0,4,2]` / `1.7`. Cross items use the dandelion display. | `MODEL-018` | `USER` |
| 1.8.9 uses `thirdperson` (not `thirdperson_righthand`) | Copying 1.12.2 `display` blocks literally fails. | `MODEL-018`, `RENDER-018` | `[V]` |
| Absent `display` = identity transform | 3D block items render full-size in hand. | `MODEL-018` | `USER` |

## 5. GUIs and containers

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| `GuiContainer.drawScreen` dims the background itself | Do not also call `drawDefaultBackground()`; that double-dims. | `GUI-001`, `API-005` | screenshot/parity |
| `GuiContainer` has no `getGuiLeft`/`getGuiTop` | Protected fields `guiLeft`/`guiTop` (`field_147003_i`/`field_147009_r`); use `ReflectionHelper` with `stable_22` names. No `renderHoveredToolTip` — the hovered-slot tooltip is drawn inside `super.drawScreen`. | `API-014` | `[V]` |
| `Slot.onPickupFromSlot` returns `void` | Not `ItemStack` (a 1.8.9-vs-1.12.2 difference). | `API-014` | `[V]` |
| `GuiButton` 3-arg constructor / draw arity | The 4-arg form is later. | `API-014` | `[V]` |
| `ICrafting.sendProgressBarUpdate(Container,int,int)` carries a **short** | Values ≥ 65536 truncate on the wire; split into low/high 16-bit halves, **capacity first**. | `API-012`, `NET-005`, `GUI-005` | harness `120000 RF` |
| `Minecraft.displayGuiScreen(null)` substitutes a fresh `GuiMainMenu` while `theWorld == null` | Vanilla `Minecraft.java:962-965`; the single-player join flow calls it twice. Do not remove the substitution (it guarantees something renders with no world). | `API-006` | runtime |

## 6. World / tile-entity data

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| `World.getWorldTime()` is time-of-day; `getTotalWorldTime()` is monotonic | Use `getTotalWorldTime()` for intervals/timers (`getWorldTime` wraps/resets and follows `/time`). | `TE-007`, `API-013` | `[V]` |
| `TileEntity.worldObj` is `protected` | External access must use `getWorld()`. | `TE-019` | `[V]` (LP matrix) |
| `hasWorld()` → `hasWorldObj()`; `getContainer(...)` → `getLockableContainer(World, BlockPos)` | 1.8.9 renames; the 1.8.9 `getLockableContainer` has no `allowBlocking` parameter. | `TE-006` | `[V]` |
| `TileEntity.validate()` must call `super.validate()` | To clear `tileEntityInvalid`. | `TE-018` | `BUILD` |
| Chunk packets carry only `writeToNBT`; no `getUpdateTag`/`handleUpdateTag` (1.9+) | Client state must be in the NBT the target actually syncs. | `TE-005`, `NET-009` | `[V]` |
| NBT item ids are registry-name `String`s | Cross-version saves are not compatible (`SAVE_COMPAT = no`). | `TE-010` | `[V]` |
| `Chunk.setBlockState` auto-creates an empty TE | It shadows a TE being restored programmatically; purge the auto-created empty tile (`removeTileEntity`) + `updateContainingBlockInfo()`. | `TE-017` | `USER` |
| Comparator output derived from TE contents | Port the source formula; override the correct 1.8.9 signature. Drum example: `amount*14/capacity` floor `+1`. | `TE-015` | `USER` |
| `getEffectiveSide()` (thread-based) vs `FMLCommonHandler.getSide()` (physical) | Single-player correctness requires the effective side. | `TE-008`, `API-015` | runtime |
| `1.8.9` text/potion constants | `ITextComponent`→`IChatComponent`, `TextComponentString`→`ChatComponentText`, `TextFormatting`→`EnumChatFormatting`; use `Potion.confusion` for nausea (logged deviation). | `API-016` | `[V]` |

## 7. World generation (determinism-vs-vanilla)

These facts come from a **from-scratch reimplementation** studied against real 1.8.9 jars (`staging/04`, `WORLDGEN-*`); they are vanilla **behavioural** facts. Verification is per the project's oracle harnesses (`USER`/harness), not a Forge mod runtime.

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| Java `HashMap` iteration order is a parity dependency | Depends on spread hash, resize, `treeifyBin` early resize (9th colliding key), and `Integer`/`Long` hashes. Consumers: `EnchantmentHelper`, `MapGenStructure` ordering, loot. | `WORLDGEN-001` | harness |
| RNG draw order and short-circuits matter | One shared `Random` per pass; any extra/short-circuited draw shifts all later output (e.g. `WorldGenIceSpike` edge `nextFloat()` must short-circuit). | `WORLDGEN-002` | harness |
| Biome-cache index transposition | Caves/ravines read `x + z*16`; the surface pass reads `z + x*16`. | `WORLDGEN-003` | harness |
| Cave vs ravine liquid/meta | Caves fill below y=11 with `Blocks.lava` (id 11) and strip floor meta; ravines use `Blocks.flowing_lava` (id 10) and keep floor meta. | `WORLDGEN-004` | unit tests, no corpus |
| Height map = `1 +` highest block with `getLightOpacity() != 0` | Built by `Chunk.generateSkylightMap`, pre-decoration. Water/ice count as opaque-ish; lava/snow layers do not. | `WORLDGEN-005` | table dumped live |
| Structure grid seeds | Scattered features `14357617`, ocean monument `10387313`, village `10387312`; stronghold ring `(1.25*spread + nextDouble()) * 32`; each gated by biome. | `WORLDGEN-006` | harness |
| Structure phases | `provideChunk` *registers*; `populate`→`generateStructure`→`addComponentParts` writes on a **different** RNG stream. | `WORLDGEN-009` | harness |
| Mesa cache | `BiomeGenMesa` caches per-world noise on first use with the previous field (0 on a fresh JVM) → `Random(0)`; one seed per JVM. | `WORLDGEN-010` | documented |
| Nether fortress `hellRNG` is shared across chunks | Not a fresh per-chunk `Random`. | `WORLDGEN-014` | harness |
| Village `sizeable` (>2 non-road pieces); `RightTurn` weight yields `LeftTurn`; placement is order-dependent | Do not expect `SHRT`. | `WORLDGEN-013` | harness |
| Biome array is a linear `(byte)` copy at `x + z*16` | `worldgen_parity` compares **pre-decoration** `provideChunk`. | `WORLDGEN-012` | harness |
| fdlibm math | `MathHelper.SIN_TABLE` is fdlibm; host `f64::sin` differs at `PI` (index 32768). `nextGaussian` needs Java `StrictMath.log`; `MathHelper.atan2` fdlibm. | `WORLDGEN-011`, `WORLDGEN-020` | table hash / assumption |
| Residual gaps | `onBlockAdded` not ported (torch drop/rail reshape), lava-spring cascade, 1-block ore edge. Keep differing chunks explicit. | `WORLDGEN-016` | documented |
| Policy tension | "Worldgen stays bug-for-bug" vs "without implementation defects" — **`UNRESOLVED`**. | `WORLDGEN-008` | — |

## 8. Known missing verification (this reference is not complete)

- `GlStateManager` *caching* root cause (`RENDER-006/007`) — `UNRESOLVED`.
- `IModel.bake` return type and custom `StateMap`→inventory-variant mechanism (`MODEL-022/023`) — `PARTIALLY_VERIFIED`.
- `TextureStitchEvent.Pre`-vs-bake ordering — undocumented.
- First-person offhand placement (`ITEM-006`) — `PARTIALLY_VERIFIED`.
- `worldgen` fdlibm exactness — assumption.

## 9. References

- `FORGE_1.8.9.md`, `MAPPINGS_AND_API_DISCOVERY.md`.
- `docs/subsystems/*` for recipes that use these facts.
- `staging/extractions/02_models_blockstates_textures.md`, `03_rendering_tesr.md`, `07_tileentity_worlddata.md`, `09_items_inventory_equipment.md`, `10_gui_containers.md`, `11_worldgen_determinism_traps.md`, `12_vanilla_api_traps.md`.
- `docs/core/VALIDATION_AND_TESTING.md` for the verification labels.
