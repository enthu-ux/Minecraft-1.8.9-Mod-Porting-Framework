# 00 — EXTRACTION INDEX
### Minecraft 1.8.9 Mod-Porting Framework — Stage 1 (Knowledge Extraction)

- **Date:** 2026-12-04
- **Input:** `staging/00_DOCUMENTATION_INVENTORY.md` and the per-mod audit reports in `staging/_audit/`.
- **Output:** 12 subsystem files with **216 structured Problem-ID records** under `staging/extractions/`.
- **Read-only:** No original document or source file was modified. No final universal documentation was written — this stage produces extraction records only.
- **Total records:** 216 (see §3 and §4).

---

## 1. Purpose and method

This stage converts the documentation audit into **reusable, structured knowledge records**, each capturing one previously encountered technical problem, its root cause (or the explicit absence of one), failed approaches, the working solution, applicability, verification level, evidence, and limitations.

- Records are organised **by technical subsystem**, not by mod.
- Source material: the per-mod audit reports (`staging/_audit/*.md`) and the original port documents they cite (`…/PORTING_LOG.md`, `…/KNOWN_ISSUES.md`, `…/RENDERING*.md`, `…/API_DELTA.md`, evidence logs, slice/investigation notes), plus `staging/_audit/_HARVEST_knowledge.md`.
- Every record cites exact file paths and headings. Quotes are preserved where the exact wording matters.
- **No cross-mod transfer is assumed.** A solution is only marked Universal when the cited evidence supports it.

### 1.1 Record template (used in every file)

```
# <ID> — <short problem name>
## Origin
- Original mod:
- Original Minecraft version:
- Target Minecraft version:
- Source document:
- Relevant section:
## Problem
## Root Cause            (or: "Root cause not established in the documentation.")
## Incorrect Approaches   (or: "None documented.")
## Correct Solution
## Technical Explanation
## Applicability
- Universal:
- Minecraft-version-specific:
- Forge-version-specific:
- Mod-specific:
## Verification
## Evidence
## Limitations
```

### 1.2 Verification taxonomy (applied strictly)

`VERIFIED` · `RUNTIME_VERIFIED` · `SERVER_VERIFIED` · `BUILD_VERIFIED` · `PARTIALLY_VERIFIED` · `UNVERIFIED` · `REJECTED`.
A successful compile is never recorded as runtime verification; most client/visual outcomes in the corpus are `USER-ATTESTED`/documentation-asserted and are labelled accordingly. Workarounds are explicitly tagged `(WORKAROUND)`.

---

## 2. Extraction files

| File | Subsystem | Prefix(es) | Records |
|---|---|---|---|
| `01_build_toolchain_reobf.md` | Build / toolchain / reobfuscation / deployment | `BUILD-` | 22 |
| `02_models_blockstates_textures.md` | Models, blockstates, textures, `display` transforms | `MODEL-` | 27 |
| `03_rendering_tesr.md` | Rendering: baked vs TESR, smart models, GL state, vertex formats | `RENDER-` | 22 |
| `04_registration_lifecycle_events.md` | Registration, lifecycle, event buses, side safety | `REG-` | 17 |
| `05_networking_sync.md` | Networking and client/server sync | `NET-` | 10 |
| `06_energy_capabilities_compat.md` | Energy, capabilities, cross-mod integration | `ENERGY-` / `COMPAT-` | 19 |
| `07_tileentity_worlddata.md` | TileEntities, NBT, world/saved data | `TE-` | 20 |
| `08_mixins_asm_at.md` | Mixins, ASM, access transformers, coremods | `MIXIN-` | 16 |
| `09_items_inventory_equipment.md` | Items, inventory, equipment, offhand, Baubles | `ITEM-` | 18 |
| `10_gui_containers.md` | GUI and containers | `GUI-` | 9 |
| `11_worldgen_determinism_traps.md` | Worldgen determinism and vanilla traps | `WORLDGEN-` | 20 |
| `12_vanilla_api_traps.md` | Cross-cutting 1.8.9 vanilla/Forge API traps | `API-` | 16 |
| **Total** | | | **216** |

---

## 3. Master record index

> IDs are unique across all files (verified). Where a topic is owned by one subsystem, other files cross-reference the owning ID.

### 3.1 `01_build_toolchain_reobf.md` (`BUILD-`)
- BUILD-001 — Toolchain pinning: Forge 11.15.1.2318 + MCP `stable_22` + ForgeGradle 2.1 + Gradle 2.7 + JDK 8
- BUILD-002 — ForgeGradle 2.1 `:reobfJar` inside `gradlew build` can silently no-op (explicit reobf required)
- BUILD-003 — MIXED reobf jars from stale incremental build state (partial SRG / partial MCP)
- BUILD-004 — `runServer` / `runClient` rewrite `build/libs` UNMAPPED (reobf must be the last step)
- BUILD-005 — `javap` “`func_` present” is insufficient; the correct gate is MCP-name ABSENCE
- BUILD-006 — False-clean verification: single byte-scan transient reads / `javap` failures score 0
- BUILD-007 — FG 2.1 does not reliably re-sync `src` → `build/sources`; delete stale build dirs first
- BUILD-008 — Clean-build discipline: never bare `gradlew clean` (destroys reusable decompiled MC sources)
- BUILD-009 — Stale incremental packaging ships a jar missing assets; `clean build` + `jar tf` verification
- BUILD-010 — Reobfuscation does not remap inherited MC calls whose `invokevirtual` owner is the mod class
- BUILD-011 — Deploy-before-smoke ordering + hash-match + no Gradle between verify and copy
- BUILD-012 — Offline dependency resolution: `file://` local Maven mirror + `--offline`
- BUILD-013 — ForgeGradle 2.1 `api` source set isolation (cannot see `src/main/java`; output not runtime/shipped)
- BUILD-014 — UTF-8 source encoding (javac defaulted to Cp1252 → unmappable-character errors)
- BUILD-015 — No annotation processor on Gradle 2.7; CleanMix rejects classic refmaps → SRG-direct refmap-less mixins
- BUILD-016 — Jar SHA256 evidence and deploy receipts (both-sides hash match)
- BUILD-017 — Dev-environment log noise is expected and must be classified, not treated as build failures
- BUILD-018 — Access-transformer re-derivation when MCP mappings change (snapshot → `stable_22`)
- BUILD-019 — Deploy-target path/instance discipline (wrong folder / wrong Prism instance)
- BUILD-020 — Stale deployed jar / deployed-artifact identity uncertainty
- BUILD-021 — Windows/PowerShell toolchain-scripting pitfalls
- BUILD-022 — Mapping choice and decompile pipeline (`stable_22`; `joined.srg` + CSVs → SpecialSource → Vineflower)

### 3.2 `02_models_blockstates_textures.md` (`MODEL-`)
- MODEL-001 — A JSON model may not declare both `parent` and `elements`
- MODEL-002 — Flat item models must parent `builtin/generated` (`item/generated` does not exist)
- MODEL-003 — `block/block` parent does not exist; use `block/cube`
- MODEL-004 — Sub-cube item models are elements-only (no parent)
- MODEL-005 — Blockstate `"model"` refs are relative to `models/block/` (double `block/` bug)
- MODEL-006 — Enumerate every variant combination in the blockstate file
- MODEL-007 — The model bake is keyed by blockstate location, not model location
- MODEL-008 — Non-standard registry names need a client `IStateMapper` to reach the clean asset domain
- MODEL-009 — `ModelResourceLocation` / `IStateMapper` are client-only and must not be touched server-side
- MODEL-010 — `missingno` from resource path / asset-domain / case mismatch
- MODEL-011 — Blocks and items share one stitched atlas; non-JSON-referenced textures must be stitched explicitly
- MODEL-012 — The block atlas rejects non-square / format-invalid textures
- MODEL-013 — Multi-frame animated textures require `.png.mcmeta` (`{"animation":{}}`)
- MODEL-014 — Registering the same texture file twice orphans the first sprite
- MODEL-015 — Forge fluid/custom blockstates silently ignore `custom` without `"forge_marker": 1`
- MODEL-016 — Asset lint: registered blocks/items/variants → blockstate+model+texture+lang exist
- MODEL-017 — `.lang` files are keyed by exact (case-sensitive) UPPERCASE locale filename
- MODEL-018 — Item held/inventory transforms: explicit `display` required; absent `display` = identity
- MODEL-019 — JSON item model scalar `"scale"` must be a JsonArray
- MODEL-020 — Register item models at end of preInit; bake runs before `init()`
- MODEL-021 — `ModelBakery.registerItemVariants` is required for every mesh-returnable MRL (else missingno)
- MODEL-022 — A custom `StateMap` suppresses the blockstate `inventory` variant (items become missingno)
- MODEL-023 — `IModel.bake` on 1.8.9 returns `IFlexibleBakedModel`, not `IBakedModel`
- MODEL-024 — Item model FILE resolution from variant names; `#inventory` stripping; `accepts()` prefix
- MODEL-025 — UV / atlas bleed: `uvLocked=false` and half-texel UV inset
- MODEL-026 — JSON encoding pitfalls: UTF-8 BOM, comma decimals, missing `uv`
- MODEL-027 — Stale/duplicate registrations and duplicate lang keys regress assets

### 3.3 `03_rendering_tesr.md` (`RENDER-`)
- RENDER-001 — Static geometry uses baked models; dynamic/neighbour geometry uses TESR or smart model
- RENDER-002 — `BlockContainer#getRenderType()` default is `-1` (block invisible)
- RENDER-003 — TESR-only blocks ship no blockstate; `builtin/entity` routes TEISR
- RENDER-004 — `ISmartBlockModel`/`getExtendedState` for neighbour/state-dependent geometry
- RENDER-005 — Bake is keyed by blockstate location, not model location; registry name must match
- RENDER-006 — `GlStateManager` use in TESRs; GL state restore; 1.8.9 lighting ON/OFF
- RENDER-007 — `FastTESR` exists in 1.8.9 but uses the `WorldRenderer` signature
- RENDER-008 — BLOCK quads: POSITION/COLOR/TEX/LIGHTMAP, no NORMAL; ITEM quads add NORMAL+PADDING
- RENDER-009 — Per-quad diffuse: `FaceBakery` values, no per-quad diffuse opt-out; `ao=false`
- RENDER-010 — Opaque TESR cells store 0 light → light per-face from the neighbour
- RENDER-011 — Multi-pass renderers: port every pass (two-pass cable/controller/machine)
- RENDER-012 — Coplanar overlays / meter seams z-fight; use panel + overlay or explicit eps
- RENDER-013 — Entity renderer registration: `IRenderFactory`, register during client preInit
- RENDER-014 — `RendererLivingEntity` third-person flip: vanilla block-item roll 170 (not 0)
- RENDER-015 — Render layers / alpha / translucency: SOLID/CUTOUT/TRANSLUCENT; item quads stock src-alpha
- RENDER-016 — `isGlobalRenderer()` absent in 1.8.9 → global rendering via `RenderWorldLastEvent`
- RENDER-017 — 1.8.9 model-pipeline landmines (`parent`+`elements`, `builtin/generated`, `block/cube`)
- RENDER-018 — Flat item / block-item `display` transforms are required and version-specific
- RENDER-019 — Texture stitching: lazily-baked model textures must be registered at `TextureStitchEvent.Pre`; never register the same file twice
- RENDER-020 — Baked cable migration attempted and rejected in-game (keep TESR)
- RENDER-021 — TESR renders a frame late during chunk-mesh rebuild (F3+A flicker)
- RENDER-022 — Multi-frame (animated) textures need `.png.mcmeta`; atlas rejects non-square/non-animated

### 3.4 `04_registration_lifecycle_events.md` (`REG-`)
- REG-001 — `@SideOnly(CLIENT)` class loaded on the server throws via FML `SideTransformer`
- REG-002 — `@ObjectHolder` classes are force-loaded in preInit, so any client-only member crashes the server
- REG-003 — `@SideOnly(CLIENT)` on a static field with an initializer leaves a dangling `<clinit>` `putstatic`
- REG-004 — `@ObjectHolder` public-field injection happens AFTER preInit (fields are null during preInit)
- REG-005 — A `@SideOnly(CLIENT)`-stripped method is absent on the server → `NoSuchMethodError`
- REG-006 — Eager server-side allocation of client-only `ModelResourceLocation` → `NoClassDefFoundError`
- REG-007 — `EventBus.register(Class)` silently registers nothing on 1.8.9
- REG-008 — Two distinct buses: FML lifecycle bus vs `MinecraftForge.EVENT_BUS`
- REG-009 — `@PreInit`/`@Init`/`@PostInit`/`@ServerStarting` are gone → `@Mod.EventHandler`
- REG-010 — FML requires a public `@Mod` constructor
- REG-011 — No `RegistryEvent.Register<Block/Item>` in 1.8.9 → register during preInit
- REG-012 — Nested `AttachCapabilitiesEvent.Item` subscriptions never fire; subscribe to the parent event
- REG-013 — `Capability` has no `cast()` in 1.8.9
- REG-014 — Registry-name migration via `FMLMissingMappingsEvent` / `MissingMapping.remap` (camelCase ↔ snake_case)
- REG-015 — Item/block registration API: `GameRegistry.registerBlock/registerItem` + `setRegistryName`, lowercase names, `GameData` mod-id prefixing
- REG-016 — `IForgeRegistryEntry` / `IForgeRegistry` do not exist in 1.8.9
- REG-017 — Duplicate TileEntity id → `IllegalArgumentException: Duplicate id` at `GameRegistry.registerTileEntity`

### 3.5 `05_networking_sync.md` (`NET-`)
- NET-001 — `SimpleNetworkWrapper` replaces the legacy `@NetworkMod` / `IPacketHandler` / `Packet250CustomPayload` stack
- NET-002 — Network handlers run off the game thread; schedule with `addScheduledTask`
- NET-003 — 1.7.10 has no server `addScheduledTask`; use a tick-drained network queue
- NET-004 — TE description packets: `getDescriptionPacket` → `S35PacketUpdateTileEntity`
- NET-005 — GUI energy/tank sync via vanilla `ICrafting.sendProgressBarUpdate` shorts (16-bit truncation)
- NET-006 — “`sendUsePacket` dropped” (server runs the same path)
- NET-007 — Off-thread GUI update inside a packet handler → client NPE / disconnect (Mekanism portable teleporter)
- NET-008 — Packet registration order / fresh discriminators (do not reuse legacy numeric ids)
- NET-009 — Server→client tile sync: chunk packets carry only `writeToNBT`; `S35` does not re-render
- NET-010 — Client-only types must not appear in common/packet class signatures or fields

### 3.6 `06_energy_capabilities_compat.md` (`ENERGY-` / `COMPAT-`)
- ENERGY-001 — `cofh.api.energy` (RF) missing at runtime because the `api` source set is compile-only
- ENERGY-002 — Forge Energy (`net.minecraftforge.energy.*` / `CapabilityEnergy`) does not exist in 1.8.9
- ENERGY-003 — Cross-mod RF-API classpath clash removes `EnergyStorage.setCapacity(int)`
- ENERGY-004 — RF interface hierarchy inversion makes `instanceof IEnergyReceiver` false
- ENERGY-005 — Reflection fallback for energy fields silently fails with `getField()` on protected fields (WORKAROUND)
- ENERGY-006 — Energy NBT restored before capacity → clamp-on-load data loss
- ENERGY-007 — Capability API: present but item-handler capability is not attached to players
- ENERGY-008 — RF API 1.8 embedded/vendored under LGPLv3 (attribution kept)
- ENERGY-009 — Shaded BuildCraft API namespace preserved for cross-mod interface identity
- ENERGY-010 — `EnergyStorageAdv`: a decoupled local energy-storage subclass
- COMPAT-001 — ForgeMultipart → MCMultiPart migration leaves a stale auto-download
- COMPAT-002 — StorageDrawers API vendored (and a DROP→restore reversal)
- COMPAT-003 — MFR DeepStorageUnit integration excluded (user decision)
- COMPAT-004 — JEI soft-dependency integration (plugin/categories; DROP then restored)
- COMPAT-005 — Tesla / MCMultiPart / OpenComputers / CommonCapabilities drop decisions
- COMPAT-006 — `isModLoaded` + guarded integration stubs (reflection / no-op)
- COMPAT-007 — Bundled/embedded third-party APIs (Mantle, `baubles.api`, IC2 API, InvTweaks, RF)
- COMPAT-008 — Cross-mod RF-API classpath clash as an integration hazard
- COMPAT-009 — Multipart parts and integration hooks intentionally omitted (Extra Utilities)

### 3.7 `07_tileentity_worlddata.md` (`TE-`)
- TE-001 — Duplicate TileEntity id crash on registration
- TE-002 — `shouldRefresh` identity-property rule (state-only block change)
- TE-003 — `isGlobalRenderer()` does not exist; TESR frustum culling
- TE-004 — TE data sync to client via description packet (`getDescriptionPacket` → `S35PacketUpdateTileEntity`)
- TE-005 — 1.8.9 chunk packets carry only `writeToNBT`; no update-tag mechanism
- TE-006 — `hasWorldObj()` replaces `hasWorld()`; `getLockableContainer` replaces `getContainer`
- TE-007 — `World.getWorldTime()` vs `World.getTotalWorldTime()`
- TE-008 — `getEffectiveSide()` single-player fix (physical vs logical side)
- TE-009 — Chunk-loading recursion and the `chunkExists` guard
- TE-010 — NBT save/load format changes and `ItemStack` id as a registry-name String
- TE-011 — Tile persistence of contents on pickup (container retrievable contents)
- TE-012 — TE registration names/ids and registry-name preservation
- TE-013 — `getStateFromMeta`/`getMetaFromState` and metadata preservation
- TE-014 — World-save compatibility (`FMLMissingMappings`) when registry names change
- TE-015 — Comparator output derived from TE contents
- TE-016 — Capability attach to a TE / player
- TE-017 — Ghost tile: auto-created empty TE shadowing the restored one
- TE-018 — `TileEntity.validate()` must call `super.validate()`
- TE-019 — `TileEntity.worldObj` is `protected` on 1.8.9; use `getWorld()`
- TE-020 — Missing base TE registration causes NBT save failure

### 3.8 `08_mixins_asm_at.md` (`MIXIN-`)
- MIXIN-001 — No Mixin annotation processor on Gradle 2.7 / MixinBooter ships no compile-time AP
- MIXIN-002 — CleanMix 0.7.2 rejects classic-format refmaps (`Invalid REFMAP JSON`)
- MIXIN-003 — FG 2.1 reobf converts code refs to SRG but leaves annotation strings untouched
- MIXIN-004 — `@Invoker`/`@Accessor` only resolve members declared in the target class (not superclass)
- MIXIN-005 — A mixin must never extend its own target (but may extend the target's superclass)
- MIXIN-006 — Mixin config `package` must be a dedicated subpackage, not the whole mod package
- MIXIN-007 — MixinBooter wiring: manifest `MixinConfigs`, hard dependency, `"client"` section, apply logs
- MIXIN-008 — Avoid `@Inject` into constructors; cross-instance access via interface, not class-cast
- MIXIN-009 — Friendly Chests per-mod ASM transformer targets do not exist on 1.8.9
- MIXIN-010 — `EventBus.register(Class)` silently registers nothing in 1.8.9 (migration never ran)
- MIXIN-011 — Friendly Chests client metadata bug fixed via access transformer (`TileEntity.field_145847_g`)
- MIXIN-012 — 1.8.9fix coremod: transformers run before FML runtime deobfuscation (silent no-op in production)
- MIXIN-013 — Coremod later removed; “no ASM, no coremod” preferred when an event reaches the interception point
- MIXIN-014 — JEI access-transformer re-derivation: entry count 6 vs 7, private `renderModel`, `META-INF/*_at.cfg`
- MIXIN-015 — FML coremod manifest: `FMLCorePlugin` + `FMLCorePluginContainsFMLMod` + `FMLAT`
- MIXIN-016 — FML `SideTransformer` rules (cross-reference to `REG-001`/`REG-003`/`REG-005`)

### 3.9 `09_items_inventory_equipment.md` (`ITEM-`)
- ITEM-001 — Offhand backport: additive storage, not a unified index (size stays 40)
- ITEM-002 — 1.8.9 armor-slot math `getSizeInventory()-1-k` blocks a unified index
- ITEM-003 — Offhand NBT persistence: slot id unsigned 150 / signed byte -106
- ITEM-004 — Offhand death-drop / clone / clear injection
- ITEM-005 — Offhand GUI slot: container index 45 and the missing shield sprite
- ITEM-006 — Offhand held-item / third-person rendering (mirrored vanilla chain, `heldItemLeft=1`)
- ITEM-007 — Offhand coverage gaps: pickup-merge (`storeItemStack`) and pickup animation deferred
- ITEM-008 — Baubles: 8th slot added; offhand/shield slot position reused
- ITEM-009 — Baubles capability attach: nested `AttachCapabilitiesEvent.Item` never fires
- ITEM-010 — Capability has no `cast()` on 1.8.9; use an unchecked `(T)` cast
- ITEM-011 — 1.8.9 `RenderItem` overwrites baked vertex colours (tint/shade lost)
- ITEM-012 — `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally
- ITEM-013 — Item NBT handling: private `stackTagCompound`, null-empty slots, offhand pickup-merge gap
- ITEM-014 — Held-item roll 170 for asymmetric full blocks (third-person `scale(-1,-1,1)`)
- ITEM-015 — `LayerHeldItem` applies an extra 0.375 scale to `renderType == 2` items (chest path)
- ITEM-016 — Inventory item brightness: dark inventory spikes; no per-quad diffuse opt-out
- ITEM-017 — Item model resolution from variant names / per-meta cache and damageable-item metadata collapse
- ITEM-018 — No `ItemColors`/`BlockColors` registries on 1.8.9; use `getColorFromItemStack`/`colorMultiplier`

### 3.10 `10_gui_containers.md` (`GUI-`)
- GUI-001 — `GuiContainer.drawScreen` dims the background itself (do not call `drawDefaultBackground()` as well)
- GUI-002 — GUI textures & slot art: transparent-RGB flood-fill and replacing slot frames
- GUI-003 — GUI button update from the netty thread → client NPE (Mekanism `GuiTeleporter.updateButtons`)
- GUI-004 — GUI side-tabs must be the real framework, not a hand-rolled approximation
- GUI-005 — Progress-bar `short` truncation (GUI-side view of the container channel)
- GUI-006 — Shift-pull: players have no `ITEM_HANDLER_CAPABILITY` on 1.8.9 (wrap the player inventory)
- GUI-007 — Slot coordinate mapping: port the *canvas/layout*, not just the slot coordinates
- GUI-008 — Container slot indices & shift-click transfer routing (generic `transferStackInSlot` else / direct-field `SlotItemHandler`)
- GUI-009 — BFS / graph discovery: preserve the algorithm and guard unloaded/neighbouring chunks

### 3.11 `11_worldgen_determinism_traps.md` (`WORLDGEN-`)
- WORLDGEN-001 — Java `HashMap` iteration order is a live parity dependency
- WORLDGEN-002 — Exact RNG draw order and eager evaluation/short-circuit
- WORLDGEN-003 — Biome-cache index transposition: caves `x + z*16` vs surface `z + x*16`
- WORLDGEN-004 — Cave vs ravine liquid and metadata differences
- WORLDGEN-005 — Height map = `1 +` highest block with `getLightOpacity() != 0`; pre-decoration
- WORLDGEN-006 — Structure grid-placement seeds and biome gates
- WORLDGEN-007 — Block id / metadata traps (documented transcription errors)
- WORLDGEN-008 — Bug-for-bug worldgen vs “fixing implementation defects” (unresolved policy tension)
- WORLDGEN-009 — Structure phases: registration writes no blocks; `populate` writes on a different RNG stream
- WORLDGEN-010 — Mesa cache: `Random(0)` per-world noise, one seed per JVM
- WORLDGEN-011 — `MathHelper.SIN_TABLE` is fdlibm; `f64::sin` differs at `PI` (index 32768)
- WORLDGEN-012 — Biome array is a linear copy at `x + z*16`; `worldgen_parity` compares pre-decoration
- WORLDGEN-013 — Village `sizeable` rule, `RightTurn`→`LeftTurn` quirk, and placement order-dependence
- WORLDGEN-014 — Nether fortress `hellRNG` is shared across chunks (not fresh per chunk)
- WORLDGEN-015 — Oracle / parity-harness methodology (Java oracle vs port probe)
- WORLDGEN-016 — Residual worldgen gaps: `onBlockAdded`, lava-spring cascade, 1-block ore edge
- WORLDGEN-017 — Extra Utilities Ender Lily: End-dimension worldgen + dungeon loot
- WORLDGEN-018 — Actually Additions worldgen: lush caves (cascading) and black quartz ore
- WORLDGEN-019 — BuildCraft oil/spring world generation and oil-field biomes
- WORLDGEN-020 — `nextGaussian`/`MathHelper.atan2` deferred (fdlibm dependency) + precision caveats

### 3.12 `12_vanilla_api_traps.md` (`API-`)
- API-001 — 1.8.9 Forge mod id is capital-`Forge`; dependency lookup is case-sensitive
- API-002 — No `ItemStack.isEmpty()` and no `ItemStack.EMPTY`; empty slots are `null`
- API-003 — No `ModelRegistryEvent`; item models are bound at the end of preInit
- API-004 — Mod `.lang` files are keyed by the exact (case-sensitive) uppercase locale filename
- API-005 — `GuiContainer.drawScreen` applies its own background dim (avoid a second `drawDefaultBackground()`)
- API-006 — `Minecraft.displayGuiScreen(null)` substitutes a fresh `GuiMainMenu` while `theWorld == null`
- API-007 — 1.8.9 has no `PotionShiftEvent`
- API-008 — `ForgeHooks.onPickBlock` matches the hotbar by strict `isItemEqual` (item + damage) + tags
- API-009 — `Item.getRegistryName()` / `Block.getRegistryName()` return a `String` in 1.8.9 (not `ResourceLocation`)
- API-010 — Forge 1.8.9 events expose public fields, not getters
- API-011 — `ItemStack.stackTagCompound` is private in 1.8.9; use accessors
- API-012 — `ICrafting.sendProgressBarUpdate` carries a `short` (16-bit truncation)
- API-013 — `World.getWorldTime()` is time-of-day; `getTotalWorldTime()` is monotonic (cross-reference `TE-007`)
- API-014 — `GuiContainer` / `GuiButton` / `Slot` 1.8.9 surface differences
- API-015 — Physical vs logical side: `FMLCommonHandler.getSide()` is physical; use `getEffectiveSide()` in single-player
- API-016 — 1.9+ text / potion / mob-effect constants were renamed

---

## 4. Ownership and cross-reference map

Several problems legitimately span subsystems. To avoid duplicate records, ownership was assigned and other files cross-reference the owner:

| Topic | Owner | Cross-referenced by |
|---|---|---|
| Client-only class leakage / `SideTransformer` | `REG-001`–`REG-006` | `MIXIN-016`, `API-015` |
| `ModelResourceLocation` server crash | `MODEL-009` | `REG-006` |
| `register(Class)` no-op | `REG-007` | `MIXIN-010` |
| Nested `AttachCapabilitiesEvent.Item` asymmetry | `REG-012` | `ITEM-009` |
| `Capability.cast()` absence | `REG-013` | `ITEM-010` |
| `getWorldTime` vs `getTotalWorldTime` | `TE-007` | `API-013` |
| `sendProgressBarUpdate` short truncation | `API-012` / `NET-005` | `GUI-005` |
| `GlStateManager` caching | `RENDER-006` | (also referenced by BuildCraft/AE1/Thermal) |
| Texture stitch / duplicate sprite | `RENDER-019` | `MODEL-011`, `MODEL-014` |
| `display` transforms / held roll 170 | `MODEL-018` | `ITEM-014`, `RENDER-014` |
| TE description packet (`S35`) | `TE-004` | `NET-004`, `NET-009` |
| `api` source-set isolation | `BUILD-013` | `ENERGY-001` |
| Refmap-less SRG-direct mixins | `MIXIN-001`/`002`/`003` | `BUILD-015` |
| RF classpath clash | `ENERGY-003`/`ENERGY-010` | `COMPAT-008` |

Other cross-references are inline within the records.

---

## 5. Evidence-strength summary (as documented)

| Verification level | Approximate share of records | Notes |
|---|---|---|
| `SERVER_VERIFIED` (boot/smoke) | some | BuildCraft, IC2, JEI, Mekanism, Thermal, AE1, Actually Additions |
| `BUILD_VERIFIED` (compile/reobf/jar) | many | compile success is never promoted to runtime |
| `PARTIALLY_VERIFIED` | some | server smoke only, client pending |
| `USER-ATTESTED` (documentation) | many client/visual records | explicitly labelled; not independently re-run |
| `UNVERIFIED` | some | proposed/assumed, e.g. `API-007` reflection workaround, `MIXIN-012` coremod no-op mechanism |
| `REJECTED` | few | e.g. `RENDER-020` baked cable, `MIXIN-013` coremod removal, `ENERGY-009` collision originally feared then recorded unfounded |

> The corpus contains **no agent-run client test**; therefore no record claims `VERIFIED`/`RUNTIME_VERIFIED` on the basis of an agent client run. This is stated per record.

---

## 6. Thin-evidence areas (honest gaps)

These were flagged by the extraction agents as having insufficient documentation; they are recorded as open rather than filled in:

- `BUILD`: exact internal mechanism of the `:reobfJar` no-op and run-task repack; `clean` semantics contradiction; `setupDecompWorkspace` policy; single-source decompile pipeline (`BUILD-022`, UNVERIFIED); AE1 `tools\build_verify.ps1` cited but source absent.
- `MODEL`: first-probe item-file-lookup cause unestablished; exact deserializer class; `StateMap`→inventory-variant mechanism conceptual only; texture-dimension rule not uniform; `TextureStitchEvent.Pre`/bake ordering undocumented.
- `RENDER`: `GlStateManager` caching root cause (`RENDER-007`); first baked-cable failure (`RENDER-020`).
- `TE`: companion TE render in `ItemRender` (`TE-020` context).
- `ITEM`: first-person offhand placement root cause unknown; `copyInventory` clone is code-equivalence only; the 170-roll rule is empirical; inventory-brightness runtime parity unverified; `ItemCameraTransforms` is not a 1.8.9 term (the `display` block is).
- `NET`/`GUI`: container BFS has no GUI-specific documentation (captured with an explicit indirect-relevance caveat, `GUI-009`).
- `MIXIN`: `MixinBooter` internals beyond the documented wiring; mixin apply logs are the main evidence.
- `WORLDGEN`: `nextGaussian`/`MathHelper.atan2` and `f64::sin` exactness are documentation-asserted, not re-verified (`WORLDGEN-020`).

---

## 7. Explicit non-actions for this stage

- **No final universal documentation** was written (per the brief).
- No original document or source file was modified, moved, renamed, or deleted.
- No assumption was promoted to fact; unknown root causes are marked verbatim.
- Failed approaches and workarounds are preserved, not pruned.
- No solution was assumed transferable between mods; `Applicability` reflects the cited evidence only.

---

*Stage 1 complete. 216 records across 12 subsystem files. Consolidation into the universal framework documentation is a later stage.*
