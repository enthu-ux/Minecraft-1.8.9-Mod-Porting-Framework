# 03 — VERSION-SPECIFIC KNOWLEDGE

### Minecraft 1.8.9 Mod-Porting Framework — Stage 2 (Cross-Mod Analysis)

- **Date:** 2026-12-04
- **Inputs (read-only):** `staging/extractions/00_INDEX.md` + the 12 extraction files
  `staging/extractions/0*.md`/`1*.md`; `staging/_audit/_HARVEST_knowledge.md` (§F/G/K/M/N/O);
  `staging/_audit/_HARVEST_crosscut.md` (§P/Q); `staging/00_DOCUMENTATION_INVENTORY.md`; and the
  original port docs cited by the records.
- **Output:** this file, organised by **source → target version delta**.
- **Read-only:** no original document or source was modified. This file is *not* final universal
  documentation; it is an organised restatement of documented, per-record knowledge with conflicts
  left open.

### How to read this file

- Each version delta lists the **records that document a change for that delta** (record ID +
  origin mod). Records overlap deltas; overlaps are stated, not duplicated silently (see §C).
- For each entry: **Original problem → Root cause → Solution → Verification evidence** (record ID +
  source path/heading).
- **§A** is *target-version facts about 1.8.9* (facts that are simply true of the target, regardless
  of source version). **§B** is *source→target mapping differences* (what a specific source version
  must change). Records that are both a target fact and a source mapping appear in both, cross-
  referenced.
- **Unproven claims are marked `[UNPROVEN]`** and never promoted to fact. Assumptions remain
  assumptions. Where documents contradict, the conflict is listed (not resolved) in §D.
- Verification tags come from the extraction records (`VERIFIED`, `RUNTIME_VERIFIED`,
  `SERVER_VERIFIED`, `BUILD_VERIFIED`, `PARTIALLY_VERIFIED`, `UNVERIFIED`, `REJECTED`,
  `USER-ATTESTED`). The corpus contains **no agent-run client test**; no record claims client
  runtime verification by the agent.

---

## §A — TARGET-VERSION FACTS ABOUT 1.8.9

These are documented as properties of the 1.8.9 target itself (Forge 11.15.1.2318, MCP `stable_22`),
independent of the source version. Source→target *mappings* are in §B.

### A.1 Registries, registration and naming

| Fact | Records | Evidence (path → heading) |
|---|---|---|
| No `RegistryEvent.Register<Block/Item>`; register during preInit | `REG-011` (Baubles, Actually Additions) | `baubles/Baubles 1.8.9/PORTING_LOG.md` → `## M2` → `### Mod class / proxies / config` |
| Registration is `GameRegistry.registerBlock/registerItem` + `setRegistryName`; names must be lowercase; `GameData.addPrefix` lowercases the active mod id | `REG-015` (AA, BuildCraft, AE1, TE) | `actually additions/PORTING/API_DELTA.md` → `## 8`; `archive/thermal series/SESSION_HANDOFF.md` → `## 6` |
| `IForgeRegistryEntry` / `IForgeRegistry` do not exist; identity is by registry-name String | `REG-016` (IC2C, AA), `API-009` | `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.26`; `JEI/PORTING/PORTING_LOG.md` → S6 |
| `Item.getRegistryName()` / `Block.getRegistryName()` return **`String`**, not `ResourceLocation` | `API-009` (IC2C, JEI) | `porting ic2c…/API_DELTA.md` → `### 1.31`; `JEI/PORTING/PORTING_LOG.md` → S6 |
| Forge mod id is capital-`Forge`; dependency lookup is case-sensitive | `API-001` (Baubles) | `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### M2 fix 1` |
| Duplicate TileEntity id → `IllegalArgumentException: Duplicate id` at `GameRegistry.registerTileEntity` | `REG-017`/`TE-001` (Mekanism) | `mekanism/PORTING/PORTING_LOG.md` → `## FIX-3` |

### A.2 Lifecycle, event buses, side safety

| Fact | Records | Evidence |
|---|---|---|
| `@PreInit`/`@Init`/`@PostInit`/`@ServerStarting` are gone → `@Mod.EventHandler` | `REG-009` (BuildCraft, TE, AE1) | `BuildCraft porting/…/API_DELTA.md` → `## Slice 1 Verified Mappings` |
| Two buses: FML lifecycle bus vs `MinecraftForge.EVENT_BUS` | `REG-008` (AE1 + cross-cutting) | `archive/Applied Energistics 1/AE-1.8.9/PORTING/API_DELTA.md` → `## 3` |
| `EventBus.register(Class)` silently registers **nothing** on 1.8.9; use an instance | `REG-007`, `MIXIN-010` (Friendly Chests) | `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 9` |
| FML `JavaAdapter` requires a **public** `@Mod` constructor | `REG-010` (Friendly Chests) | `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 4` |
| `@ObjectHolder` classes are force-loaded in preInit (`Class.forName(..., true, ...)`) → any client-only member crashes the server | `REG-002` (Mekanism) | `mekanism/PORTING/API_DELTA.md` → `### Server path that force-loads mod classes` |
| `@ObjectHolder` injection happens **after** preInit (fields are `null` during preInit); use `GameRegistry.findItem` | `REG-004` (Baubles) | `baubles/Baubles 1.8.9/PORTING_LOG.md` → `## M3a` |
| FML `SideTransformer`: a `@SideOnly(CLIENT)` class loaded on server throws; a `@SideOnly(CLIENT)` field/method is removed on server | `REG-001`, `REG-003`, `REG-005`, `REG-006`, `MIXIN-016` | `mekanism/PORTING/API_DELTA.md` → `### FML SideTransformer rules`; `BuildCraft porting/…/API_DELTA.md` → Slice 7 note 32; `porting ic2c…/API_DELTA.md` → `### 1.31` |
| `@SideOnly(CLIENT)` on a static field with an initializer leaves a dangling `<clinit>` `putstatic` → `NoSuchFieldError` | `REG-003` (Mekanism) | `mekanism/PORTING/PORTING_LOG.md` → `## FIX-2` |
| Physical vs logical side: `FMLCommonHandler.getSide()` is physical; use `getEffectiveSide()` in single-player | `API-015`/`TE-008` (AE1, IC2C) | `AE-1.8.9/PORTING/STATE.md` → `## Root-cause fix 3b-4`; `porting ic2c…/API_DELTA.md` → `### 1.11` |

### A.3 Capabilities, energy, items

| Fact | Records | Evidence |
|---|---|---|
| `Capability` has no `cast()`; use unchecked `(T)` cast | `REG-013`/`ITEM-010` (Baubles) | `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### Pre-verified for M2` |
| `AttachCapabilitiesEvent` is **not generic**; nested `AttachCapabilitiesEvent.Item` subscriptions did **not** fire (parent + `instanceof Item` used instead) | `REG-012`/`ITEM-009` (Baubles) | `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### M2 fix 2` |
| Forge Energy (`net.minecraftforge.energy.*` / `CapabilityEnergy`) does **not** exist in 1.8.9 | `ENERGY-002` (AA, RS, EU, TE) | `refined storage porting project/PORTING/ASSUMPTIONS.md` → `## Non-blocking notes`; `actually additions/PORTING/ASSUMPTIONS.md` → `## Cross-version API facts` |
| No `ItemStack.isEmpty()` and no `ItemStack.EMPTY`; empty slots are `null` | `API-002`/`ITEM-013` (Baubles, AA, IC2C, RS) | `baubles/…/PORTING_LOG.md` → `### M1b`; `actually additions/PORTING/API_DELTA.md` → `## 2` |
| `ItemStack.stackTagCompound` is **private**; use accessors | `API-011`/`ITEM-013` (TE/CoFH) | `thermal expansion classic/…/API_DELTA.md` → `## General (all slices)` |
| No `ItemColors`/`BlockColors` registries; tint via `Item.getColorFromItemStack` / `Block.colorMultiplier` | `ITEM-018` (JEI, IC2C, RS, TE) | `JEI/PORTING/API_DELTA.md` → A15/A22 |
| No offhand / `EnumHand`; `stack.stackSize` is a public field | `ITEM-001..007` (offhand), IC2 `API_DELTA.md` `### 1.2/1.3` | `porting ic2c…/API_DELTA.md` → `### 1.2`, `### 1.3` |
| 1.8.9 item vertex format has a 5th `PADDING_1B` element; BLOCK quads have no NORMAL | `RENDER-008`, `MODEL-*`, OpenBlocks Tank | `refined storage porting project/PORTING/RENDERING.md` → `## Decisions` |
| `ItemStack` NBT slot for the offhand (1.9 convention) is unsigned 150 = signed byte −106 | `ITEM-003` (offhand) | `offhand/PORTING_LOG.md` → `§M2` |

### A.4 Models, textures, rendering

| Fact | Records | Evidence |
|---|---|---|
| No `ModelRegistryEvent`; item models bound at end of preInit (`ModelLoader.setCustomModelResourceLocation`) | `API-003` (Baubles, Friendly Chests) | `baubles/…/PORTING_LOG.md` → `## M3a` |
| A JSON model may not declare both `parent` and `elements` | `MODEL-001` (mixed) | `refined storage porting project/PORTING/PORTING_LOG.md` → `### What was done` (Slice 2) |
| Flat items parent `builtin/generated` (`item/generated` does not exist) | `MODEL-002` (mixed) | `AE-1.8.9/PORTING/RENDERING.md` → `## Client fix 1` |
| `block/block` parent does not exist; use `block/cube` | `MODEL-003` | `openblocks/…/ARCHITECTURE.md` → `### Auto Anvil` |
| Blockstate `"model"` refs are relative to `models/block/` | `MODEL-005` | `AE-1.8.9/PORTING/API_DELTA.md` → §9 |
| Blocks and items share one stitched atlas; non-square/non-animated textures are rejected | `MODEL-011`, `MODEL-012`, `RENDER-022` | `archive/thermal series/RENDERING.md` → `§Model/asset gotchas` |
| `BlockContainer#getRenderType()` default is `-1` → block invisible | `RENDER-002` | `thermal expansion classic/…/PORTING_LOG.md` → `CF1-2` |
| Render type `2` is the legacy chest path (`LayerHeldItem` extra 0.375 scale) | `ITEM-015`/`RENDER-014` | `AE-1.8.9/PORTING/RENDERING.md` → `## Model rules` |
| `isGlobalRenderer()` does not exist → global rendering via `RenderWorldLastEvent` | `RENDER-016`/`TE-003` | `actually additions/PORTING/PORTING_LOG.md` → `## SLICE 2b` item 2 |
| 1.8.9 caches GL state → `GlStateManager` mandatory | `RENDER-006` | `BuildCraft porting/…/API_DELTA.md`; `AE-1.8.9/…/RENDERING.md` |
| `RenderItem` overwrites baked vertex colours (tint/shade) | `ITEM-011` | `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 15` fix round 12 |
| No per-quad diffuse opt-out in 1.8.9 `BakedQuad` | `ITEM-016`/`RENDER-009` | `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3i` |

### A.5 GUI, networking, world data

| Fact | Records | Evidence |
|---|---|---|
| `GuiContainer.drawScreen` dims the background itself (avoid a second `drawDefaultBackground()`) | `GUI-001`/`API-005` | `baubles/…/PORTING_LOG.md` → `### M3b fix` |
| `GuiContainer` has no `getGuiLeft`/`getGuiTop`/`renderHoveredToolTip`; `GuiButton.drawButton` is 3-arg; `Slot.onPickupFromSlot` returns void | `API-014` (Baubles, IC2C) | `baubles/…/PORTING_LOG.md` → `### GUI`, `### M2 verification evidence` |
| `ICrafting.sendProgressBarUpdate` carries a **short** (16-bit truncation) | `API-012`/`NET-005`/`GUI-005` | `archive/thermal series/ARCHITECTURE.md` → `### 13.3 Networking` |
| `SimpleNetworkWrapper` replaces the legacy packet stack; handlers run off the game thread → `addScheduledTask` | `NET-001`, `NET-002` | `BuildCraft porting/…/API_DELTA.md` → slice 4 |
| Forge 1.8.9 events expose public **fields**, not getters | `API-010` (Baubles, BuildCraft, IC2C, JEI, Friendly Chests) | multiple; see `JEI/PORTING/PORTING_LOG.md` → S4/S6 |
| 1.8.9 chunk packets carry only `writeToNBT`; no update-tag mechanism; `S35` does not re-render | `NET-009`/`TE-005`, `TE-004` | `refined storage porting project/PORTING/PORTING_STATUS.md` → `DISK-NBT SYNC FIX` |
| TE description packet: `getDescriptionPacket` → `S35PacketUpdateTileEntity`; `markBlockForUpdate` queues it | `TE-004`/`NET-004` | `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3l` |
| `TileEntity.worldObj` is `protected`; use `getWorld()`; `hasWorldObj()` replaces `hasWorld()` | `TE-006`/`TE-019` | `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` → §3 |
| `getWorldTime()` is time-of-day; `getTotalWorldTime()` is monotonic | `TE-007`/`API-013` | `BuildCraft porting/…/API_DELTA.md` → Slice 7 notes 18/30 |
| `TileEntity.validate()` must call `super.validate()` | `TE-018` | `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 1` item 8 |

### A.6 Vanilla/Forge API absent-or-renamed (1.9+ concepts)

| Fact | Records | Evidence |
|---|---|---|
| `ITextComponent`→`IChatComponent`, `TextFormatting`→`EnumChatFormatting`, `MobEffects.*`→`Potion.*`, `Enchantments`→`Enchantment.*`, `SoundEvents`/`SoundEvent` absent (string names) | `API-016` (IC2C, AA, Baubles) | `actually additions/PORTING/API_DELTA.md` → `## 1. Text / chat`, `## 10` |
| No `SoundEvent` registry; use string ids + `sounds.json` | `API-016`, `ENERGY`/audio notes | `porting ic2c…/API_DELTA.md` → `§1.1` |
| `net.minecraft.util.math.*` → `net.minecraft.util.*`; `Vec3d`→`Vec3`; `RayTraceResult`→`MovingObjectPosition` | `API-*` package-move records | `actually additions/PORTING/API_DELTA.md` → `## 0. Packages that moved` |
| No `PotionShiftEvent` in 1.8.9 | `API-007` (`[UNPROVEN]` fix; event absent verified) | `1.8.9fix/docs/ARCHITECTURE.md` → `## Runtime behavior` |
| `Minecraft.displayGuiScreen(null)` substitutes a fresh `GuiMainMenu` while `theWorld == null` | `API-006` | `1.8.9fix/docs/INVESTIGATION.md` → `## 1` |
| `ForgeHooks.onPickBlock` matches the hotbar by strict `isItemEqual` (item + damage) + tags | `API-008` (Extra Utilities) | `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3k` |
| No `PotionType`/`PotionUtils`; brewing on metadata + `PotionHelper`/`BrewingRecipeRegistry` | JEI `API_DELTA.md` A08/A09; `JEI/PORTING/PORTING_LOG.md` → S5 | see §D conflict on `getRecipes()` |

---

## §B — SOURCE → TARGET MAPPING DIFFERENCES, BY DELTA

> Records may appear under more than one delta when their origin column names several source
> versions. The **origin** column in each record is authoritative; overlaps are noted.

### B.1 — 1.5.2 → 1.8.9

**Mods:** DartCraft (Beta 0.1.20), BuildCraft (3.7.4 / Forge 7.8.1.738), Thermal Expansion Classic
A (2.4.6.0 + CoFH Core 1.5.2.5), AE1 (1.5.2 reference / 1.8.9 port).

**Mapping changes documented:**

- **`cpw.mods.fml.*` → `net.minecraftforge.fml.*` (≈310 imports in AE1).**
  `REG-009`, `NET-001`. Evidence: `AE-1.8.9/PORTING/API_DELTA.md` → `## 1`.

- **`ForgeDirection` → `EnumFacing`; `ChunkCoordinates` → `BlockPos`; `TileEntity.xCoord/yCoord/zCoord` → `getPos()`.**
  `TE-019`, `API-015`. Origin BuildCraft/AE1/TE. Evidence: `AE-1.8.9/PORTING/API_DELTA.md` → `## 1`;
  `BuildCraft porting/…/API_DELTA.md` → `## 1.8.9 API adaptations §1`.
  - Recorded nuance: ordinal order `DOWN, UP, NORTH, SOUTH, WEST, EAST` is identical
    (`BuildCraft porting/…/SLICE9E…` → "1.8.9 API adaptations" §1).

- **`Icon`/`IconRegister` → `TextureAtlasSprite`/`TextureMap`; one stitched atlas.**
  `MODEL-011`, `MODEL-012`. Evidence: `BuildCraft porting/…/API_DELTA.md` → slice 6;
  `lp/LP_1.8.9_PORT_DELTA.md` → `§1 S2`.

- **Legacy packet stack (`@NetworkMod`/`IPacketHandler`/`Packet250CustomPayload`/`PacketDispatcher`) → `SimpleNetworkWrapper`; handlers off-thread → schedule on the game thread.**
  `NET-001`, `NET-002`. Origin BuildCraft, DartCraft, TE-A, AE1 (1.6.4). Evidence:
  `BuildCraft porting/…/API_DELTA.md` → slice 4; `thermal expansion classic/…/API_DELTA.md` → `## General`;
  `DartCraft-1.8.9/docs/M03_FEASIBILITY.md` → `§2`.
  - **1.5.2 nuance:** the *legacy* `ICrafting.sendProgressBarUpdate` short channel still exists in
    1.8.9 and is reused (`API-012`/`NET-005`/`GUI-005`).

- **`LiquidStack`/`LiquidTank`/`ITankContainer`/`LiquidContainerRegistry` → `FluidStack`/`FluidTank`/`IFluidHandler`.**
  `ENERGY-009` (TE-A shaded BC power) and `thermal-expansion.md` §K. Evidence:
  `BuildCraft porting/…/SLICE9C…` mapping table; `thermal expansion classic/…/API_DELTA.md` → `## Fluids`.
  - `ITankContainer.fill(int,…)` overloads dropped; `canFill`/`canDrain` added.

- **Numeric block/item IDs gone → registry names; `Configuration.getBlock/getItem` have no equivalent.**
  `REG-015`, `TE-010`, `TE-012`. Evidence: `DartCraft-1.8.9/docs/M04_FEASIBILITY.md` → `§3`;
  `AE-1.8.9/PORTING/API_DELTA.md` → `§7`; `BuildCraft porting/…/API_DELTA.md` → Behavioral Adaptations 3/8.

- **`ItemStack.writeToNBT` writes the inner item `id` as a registry-name String (cross-version SAVE_COMPAT = no).**
  `TE-010`. Evidence: `AE-1.8.9/PORTING/API_DELTA.md` → `§11`.

- **`World.getBlockMetadata(x,y,z)` absent → derive from `IBlockState`; `AxisAlignedBB`/`Vec3` immutable.**
  `TE-013`. Evidence: `AE-1.8.9/PORTING/API_DELTA.md` → `§1`, `§2`.

- **`BlockContainer#getRenderType()` returns `-1` by default → override to `3` (block otherwise invisible).**
  `RENDER-002`, `ITEM-015`. Origin DartCraft/TE-A. Evidence:
  `DartCraft-1.8.9/docs/PORTING_STATUS.md` → `## Key discoveries`;
  `openblocks/…/PORTING_LOG.md` → Tank fix loop 1.

- **`ISimpleBlockRenderingHandler`/`getRenderType()` custom render types gone → baked models or TESRs.**
  `RENDER-001`, `RENDER-017`. Evidence: `BuildCraft porting/…/SLICE9_TRANSPORT_INVESTIGATION.md` → "1.8.9 API realities" item 3.

- **Item model parent rules (1.5.2 flat billboards → `builtin/generated`).**
  `MODEL-002`, `MODEL-004`, `MODEL-005`, `MODEL-019`. Evidence:
  `extrautilities-1.8.9/RENDERING.md` → `## Chandelier (M6)`; `AE-1.8.9/PORTING/RENDERING.md` → `## Client fix 1`.

- **`IIcon` per-icon registration replaced by JSON models; run-time-generated textures must be pre-baked.**
  `MODEL-011`, `MODEL-014`. Evidence: `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 9` M9b item 4.

- **`Item.getIconIndex`/`getItemDisplayName` → model metadata / `getItemStackDisplayName`; damage-based icons → metadata item models.**
  `ITEM-017`. Evidence: `BuildCraft porting/…/API_DELTA.md` → slice 1/slice 12 tables; `SLICE9E…` §8.

- **`@PreInit`/`@Init`/`@PostInit` → `@Mod.EventHandler` + `FML*Event`.** `REG-009`.

- **`MinecraftForge.setToolClass` → `Item.setHarvestLevel`/`ItemTool`; `EnumHelper.addToolMaterial`/`addArmorMaterial` shapes.**
  DartCraft `M06_FEASIBILITY.md` §2, `M07_FEASIBILITY.md` §2.

- **`ITickHandler`/`ITickType` gone → `ClientTickEvent`/`ServerTickEvent`/`RenderWorldLastEvent`.**
  DartCraft `M07_FEASIBILITY.md` §2.

- **`Packet132TileEntityData` → `SPacketUpdateTileEntity`; TE sync via description packets + `detectAndSendChanges/updateProgressBar`.**
  DartCraft `M05_FEASIBILITY.md` §2 / `M08_FEASIBILITY.md` §2; `TE-004`/`NET-004`.

- **1.5.2 fluid package `net.minecraftforge.liquids` gone → Forge fluid API.** `thermal-expansion.md` §K; `ENERGY-009`.

- **1.5.2 `cofh.block.BlockFluidClassic` upstreamed into Forge.** TE-A `PORTING_LOG.md` `S6-D1`.

- **`Block.rotateBlock` 1.8.9 default cycles any `facing`/`rotation` property (vs 1.5.2 `RotationHelper`).**
  `BuildCraft porting/…/API_DELTA.md` → `## Wrench rotation default`.

**Record notes (problem/root cause/solution/verification):**

- `BUILD-009` (DartCraft): stale incremental packaging shipped a jar missing assets.
  *Problem:* models/textures absent from `build/libs` though present in `src`/`build/resources`
  ("missingno" mistaken for a model-binding bug). *Root cause:* `processResources` reported
  UP-TO-DATE while the reobf step repacked the jar. *Solution:* always `clean build` + verify with
  `jar tf build\libs\*.jar | Select-String <asset>`. *Verification:* `RUNTIME_VERIFIED` (missingno)
  + `BUILD_VERIFIED`. Evidence: `DartCraft-1.8.9/docs/HANDOFF.md` → `## 3` item 7.

- `TE-017` (DartCraft): ghost tile — `Chunk.setBlockState` auto-creates an empty tile that shadows
  a restored one; fixed by purging the auto-created empty TE (`removeTileEntity` after
  `setBlockState`, before install) + `updateContainingBlockInfo()`. Evidence:
  `DartCraft-1.8.9/docs/PORTING_LOG.md` → `## 2026-09-20 — ghost-tile hunt`.

- `RENDER-020` (IC2 Classic, 1.7.10 origin but same class of problem for 1.5.2-style rendering):
  baked-cable migration attempted and **rejected in-game**; keep TESR. `REJECTED`. Evidence:
  `ic2 classic/M04_CABLE_BAKED_MODEL_FEASIBILITY.md` → `§I verdict C`; reverts commit `c5bc977`.

- `WORLDGEN-019` (BuildCraft): oil/spring world generation and oil-field biomes; numeric biome-id
  collisions relocated 160/161 → 126/127 with write-back. Evidence:
  `BuildCraft porting/…/API_DELTA.md` → Behavioral Adaptations items 3, 8.

- `MODEL-008`/`REG-015` (BuildCraft): module-prefixed registry names
  (`buildcraft|energy:engineBlock`) vs clean asset domain (`buildcraft:...`) require a client
  `IStateMapper`. Evidence: `BuildCraft porting/…/API_DELTA.md` → slice 7 notes 1/14/27/34.

- `ENERGY-009` (TE-A): the shaded `buildcraft.api.power` namespace was preserved for cross-mod
  interface identity — later reverted per `S2-D7` ("collision fear was unfounded"). `[CONFLICT §D]`.

- `GUI-004` (DartCraft): GUI side-tabs must be the real framework (the actual Thermal Expansion
  1.8.9 CoFH tab framework), not a hand-rolled approximation. Evidence:
  `DartCraft-1.8.9/docs/KNOWN_ISSUES.md` C13 (updated 2026-12-03).

- `NET-008` (DartCraft): packet registration order / fresh discriminators (don't reuse legacy
  numeric ids). The "legacy ids as payload" trick is DartCraft-specific. Evidence:
  `DartCraft-1.8.9/docs/M03_FEASIBILITY.md` → `§2`.

---

### B.2 — 1.6.4 → 1.7.10 (AE1 `port-1.7.10`) — *target is 1.7.10, not 1.8.9*

> This delta is included because the corpus contains it, but **its target is 1.7.10**; it is
> reference-only for the 1.8.9 framework and must not be promoted to 1.8.9 guidance.

**Mapping changes documented (from `ae1\port-1.7.10\PORTING\API_DELTA.md` §§A–I):**

- `Block(Material)`/`Item()` (no id ctors); `Block.blocksList[]` → `Block.blockRegistry`;
  `Item.itemsList[]` → `Item.itemRegistry`.
- `world.getBlockId` → `world.getBlock`; `getBlockTileEntity` → `getTileEntity`; `setBlock` takes `Block`.
- `Icon` → `IIcon`; `IconRegister` → `IIconRegister`; no JSON model pipeline.
- `IInventory.getInvName` → `getInventoryName`; `isInvNameLocalized` → `hasCustomInventoryName`;
  `onInventoryChanged` → `markDirty`; `ISidedInventory.getAccessibleSlotsFromSide` → `getSlotsForFace`.
- `@NetworkMod`/`IPacketHandler`/`Packet250CustomPayload`/`PacketDispatcher` removed →
  `SimpleNetworkWrapper`/`IMessage`/`IMessageHandler`; handlers on Netty thread; **no server
  `addScheduledTask`** → tick-drained queue (`NET-003`).
- Tick registration bus split: `FMLCommonHandler.instance().bus()` for `TickEvent`,
  `MinecraftForge.EVENT_BUS` for world events.
- `Configuration.getItem/getBlock` removed → `get(category,key,default)`; `WorldGenMinable`
  ctor `(Block,int,int,Block)`.
- Systems that must **not** be invented in 1.7.10: `BlockPos`, `EnumFacing`, `IBlockState`,
  `IProperty`, `ITickable`, `EnumHand`, JSON blockstates/models, capability handlers.
- `field_82253_i` → `field_146123_n`/`hovered`.

**Records:**

- `TE-009` (AE1): chunk-loading recursion → `StackOverflowError`; `TileCableBase.validate()`
  probed unloaded chunks; fixed with `ChunkProvider.chunkExists` + lazy rebuild. Evidence:
  `ae1\port-1.7.10\PORTING\PORTING_LOG.md` → "Client fix 3-3".
- `NET-003` (AE1): no server `addScheduledTask` in 1.7.10; use a single central tick-drained
  network queue. Evidence: `ae1\port-1.7.10\PORTING\ARCHITECTURE.md` lines 78–84.
- Reobf trap (origin also cited at `BUILD-010`): an interface re-declaring a vanilla-inherited
  method (`getWorld` → `func_145831_w`) throws `AbstractMethodError` in the production jar; dev-jar
  smokes cannot catch it. Evidence: `ae1\port-1.7.10\PORTING\STATE.md` → "Crash fix 3b-5".
- Rendering recursion: `renderInventoryBlock` → `renderBlockAsItem` `StackOverflowError`; manual
  `Tessellator` box. Evidence: `ae1\port-1.7.10\PORTING\PORTING_LOG.md` → "Client crash fix 3-1".
- `[UNPROVEN]`: the whole AE1 1.7.10 ledger is 43/547 rows `SERVER-VERIFIED`; most rows
  `NOT-STARTED` (from `FEATURE_LEDGER.md`). `SAVE COMPAT` "a raw 1.6.4 world is not promised to
  load" (`ASSUMPTIONS.md` §Mission parameters).

---

### B.3 — 1.7.10 → 1.8.9

**Mods:** IC2 Classic (1.7.10 line, JAR 1.2.6), Extra Utilities (1.2.12), Mekanism (1.7.10 +
unreleased 1.8.9 branch), Thermal Series B (1.7.10R4.1.5), Tinkers' Construct + Mantle.

**Mapping changes documented:**

- **Mapping table:** `ForgeDirection→EnumFacing`, `ChunkCoordinates→BlockPos`,
  `ISidedInventory(int)→EnumFacing`, `SlotFurnace→SlotFurnaceOutput`,
  `IIcon/RenderBlocks/ISimpleBlockRenderingHandler` → JSON models + state mappers/TESRs,
  `Tessellator.instance → Tessellator.getInstance().getWorldRenderer()`,
  `cpw.mods.fml.* → net.minecraftforge.fml.*`. `API_DELTA.md` "1.7.10 → 1.8.9 mappings already
  applied by the source (spot-verified)" (`mekanism/PORTING/API_DELTA.md`).

- **`getWorldTime()` vs `getTotalWorldTime()`** — `TE-007`/`API-013` (BuildCraft 1.5.2 origin,
  but the migration hit IC2C/Extra Utilities/Thermal/machines). Evidence:
  `BuildCraft porting/…/API_DELTA.md` → Slice 7 notes 18/30; `thermal expansion classic/…/PORTING_LOG.md` → `S1-D8`.

- **`IInventory` gained `removeStackFromSlot`, `openInventory`, `closeInventory`,
  `getField/setField/getFieldCount`, `clear`; `ISidedInventory` uses `EnumFacing`;
  `onInventoryChanged`→`markDirty`.** `AE-1.8.9/PORTING/API_DELTA.md` → §1; IC2C `KNOWN_ISSUES.md` M02.

- **`Item.getRegistryName()` String; `ModelResourceLocation` is client-only.**
  `API-009`, `REG-006`. IC2C `PORTING/API_DELTA.md` → §2.31.

- **`net.minecraft.util.math.{BlockPos,AxisAlignedBB}` → `net.minecraft.util.{BlockPos,AxisAlignedBB}`;
  `IBlockState` has no `isFullCube()`; `SoundType` absent → `Block.SoundType`.**
  `porting ic2c…/PORTING/STATE.md` → `## Key 1.8.9 deltas`.

- **`OreDictionary.getOreIDs` throws if `stack == null` OR `stack.getItem() == null`.**
  `ic2 classic/PORTING_LOG.md` 2026-11-29.

- **`IBlockAccess.getCombinedLight` is `@SideOnly(CLIENT)` and stripped from the dedicated server.**
  `REG-005`; `BuildCraft porting/…/API_DELTA.md` → Slice 7 note 32.

- **`TileEntity.getDescriptionPacket`/`onDataPacket` (`S35PacketUpdateTileEntity`) is the TE
  description sync; `markBlockForUpdate` queues it.** `TE-004`/`NET-004`.

- **Container window properties are shorts → split large values into two 16-bit halves.**
  `API-012`/`NET-005`/`GUI-005`. `porting ic2c…/PORTING/STATE.md`.

- **`MinecraftServer.getPlayerList()` → `getConfigurationManager()`; `OutputBuffer.writeForgeEntry`/
  `InputBuffer.readForgeRegistryEntry` for 1.8.9 registry interfaces.** `REG-016`;
  `porting ic2c…/PORTING/STATE.md`.

- **`EntityItem.age` private with no setter; `setDead()` operative; `getExplosionResistance` 6-arg
  gone → `(World,BlockPos,Entity,Explosion)`; `explosion.exploder` private.**
  `extrautilities-1.8.9/PORTING_LOG.md` → M12 item 5 / M9b item 3.

- **`Blocks.fence` split into per-wood variants; `EnumParticleTypes` replaces particle strings;
  `BlockCompressed` (MapColor ctor) gone.**
  `extrautilities-1.8.9/PORTING_LOG.md` → M6 item 2 / M1 item 6 / M7 item 1.

- **`Item.doesContainerItemLeaveCraftingGrid` does not exist in 1.8.9 (added 1.9) →
  `getRemainingItems`.** `thermal-expansion.md` §K; `extrautilities-1.8.9/PORTING_LOG.md` → M12 item 8.

- **`func_146097_a(stack,true,false)` → `dropItem(...)`; `getCommandSenderName()` → `getName()`;
  old `getBackgroundIconIndex`/`func_94602_b` removed.** Tinkers `BACKPORT_STATUS.md` lines 139–147.

- **`IInventory` extends `IWorldNameable`; `getStackInSlotOnClosing`→`removeStackFromSlot`;
  `getInventoryName`→`getName`; add `getDisplayName`.**
  Tinkers `BACKPORT_STATUS.md` §Investigation 134–138.

- **GL must go through `GlStateManager` (1.8.9 caches GL state).** `RENDER-006`; Tinkers
  `BACKPORT_STATUS.md` §Testing Round 3.

- **1.8.9 `InventoryPlayer` layout:** `mainInventory[36]+armorInventory[4]`, size 40, NBT slots
  0-35/100-103 (`ITEM-001`, offhand; also relevant to any 1.7.10 inventory extension).

**Records (selected, with problem/root cause/solution/verification):**

- `RENDER-021` (Thermal B): TESR renders a frame late during chunk-mesh rebuild (F3+A flicker);
  replaced by baked two-pass `BakedMachineModel`. Evidence:
  `archive/thermal series/RENDERING.md` → `§R5`; `PORTING_LOG.md` → `§2026-09-08 — Session 3`.
  `PARTIALLY_VERIFIED` (client test pending/looped).

- `ENERGY-002` (EU/TE-B, with 1.5.2/1.9.4/1.11.2): Forge Energy absent → embed the RF 1.8 API as
  the energy bridge. Evidence: `extrautilities-1.8.9/DEPENDENCIES.md` lines 13–16;
  `archive/thermal series/…`. `[Embedded API licence LGPLv3, attribution kept: ENERGY-008]`.

- `COMPAT-001` (Mekanism): ForgeMultipart → MCMultiPart migration leaves a stale auto-download
  (`etc/core/dependancies.info`); delete it. Evidence: `mekanism/PORTING/PORTING_LOG.md` → `## FIX-4`.

- `COMPAT-009` (Extra Utilities): multipart parts and integration hooks intentionally omitted.
  Evidence: `extrautilities-1.8.9/ARCHITECTURE.md` lines 53–57.

- `TE-015` (Extra Utilities): comparator output derived from TE contents
  (`amount*14/capacity+1`); capacities 256,000 mB (iron) / 65,536,000 mB (bedrockium). Evidence:
  `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 15`.

- `WORLDGEN-017` (Extra Utilities): Ender Lily End-dimension worldgen + dungeon loot. Evidence:
  `extrautilities-1.8.9/PORTING_LOG.md` → M10.

- `TE-011` (Extra Utilities/OpenBlocks): tile persistence of contents on pickup; NBT key names and
  the sneak-wrench/stick pickup gesture are mod-specific. Evidence:
  `extrautilities-1.8.9/PORTING_LOG.md` → M3l/M15; `openblocks/…/PORTING_LOG.md` → Tank fix loop 6.

- `MODEL-025` (IC2C/Extra Utilities): UV/atlas bleed → `uvLocked=false` + half-texel UV inset.
  Evidence: `ic2 classic/TESTING.md` → M10; `porting ic2c…/PORTING/RENDERING.md` → `## Vertex rules`.

- `MODEL-007` (IC2C): bake is keyed by blockstate location, not model location; the
  `"cable"→"cableBlock"` example is IC2-specific. Evidence:
  `ic2 classic/PORTING_LOG.md` → M10 polish 2b.

- `ITEM-012` (IC2C): `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally; only a
  negative result means "no tint". `PARTIALLY_VERIFIED` (retest pending). Evidence:
  `ic2 classic/PORTING_LOG.md` 2026-11-30.

- `TE-020` (IC2C 1.10.2): missing base `TileEntityBlock` registration causes NBT save failure.
  Evidence: `porting ic2c…/PORTING/AUDIT.md` #8.

- `REG-017`/`TE-001` (Mekanism): duplicate TE id `ChemicalOxidizer`/`ChemicalInfuser` registered in
  two code paths; server-only because `ClientProxy` overrides without `super()`. Evidence:
  `mekanism/PORTING/PORTING_LOG.md` → `## FIX-3`. `SERVER_VERIFIED` (boot).

- `TE-002` (Mekanism): `shouldRefresh` must return true when a stored identity property changes,
  not only when the block changes; the property-exclusion list (`facing`/`active`/`recipe`) is
  Mekanism-specific. Evidence: `mekanism/PORTING/PORTING_LOG.md` → `## FIX-8`.

- `BUILD-012`/`BUILD-013`/`BUILD-014` (Mekanism): offline `file://` Maven mirror; FG 2.1 `api`
  source-set isolation (cofh API not shipped/runtime); UTF-8 source encoding. Evidence:
  `mekanism/PORTING/PORTING_LOG.md` → `## BUILD-1/2/3`. `BUILD_VERIFIED` / `RUNTIME_VERIFIED`.

- `NET-007`/`GUI-003` (Mekanism): off-thread GUI update inside a packet handler → client
  NPE/disconnect (`GuiTeleporter.updateButtons`); fixed with `Minecraft.getMinecraft().addScheduledTask(...)`.
  `USER-ATTESTED` (P0-7 "user-verified"). Evidence: `mekanism/PORTING/PORTING_LOG.md` → `## FIX-7`.

- `NET-010` (Mekanism): client-only types must not appear in common/packet class signatures or
  fields; `PartSidedPipe`/`Gas`/`InfuseType` remain a monitoring risk (`RISK-1`). `UNVERIFIED`.

---

### B.4 — 1.9 → 1.8.9

**Mod:** offhand backport (vanilla 1.9 mechanic). Also referenced by the `1.8.9fix` client-fix mod
(upstream reference 1.9+), though that mod is not a port.

**Source facts (1.9) and the 1.8.9 constraint:**

- 1.9 offhand is `ItemStack[1]` `field_184439_c`; NBT `(byte)(k+150)` = unsigned 150 = byte −106.
  `ITEM-003`. Evidence: `offhand/PORTING_LOG.md` → `§M2`.
- 1.9 `getSizeInventory` = 41 (main 0-35, armor 36-39, offhand 40). `ITEM-001`, `ITEM-002`.
- 1.9 `ContainerPlayer` appends `new Slot(playerInventory, 40, 77, 62)` at container index 45 with
  texture `minecraft:items/empty_armor_slot_shield`. `ITEM-005`.
- 1.9 swap key: `new KeyBinding("key.swapHands", 33, "key.categories.inventory")`, C07
  `SWAP_HELD_ITEMS`. `ITEM-` (offhand M3). Evidence: `offhand/PORTING_LOG.md` → `§M3`.

**Mapping changes / solution:**

- `ITEM-001` (additive storage, size stays 40): *problem* porting the 1.9 unified index onto
  `InventoryPlayer[40]`; *root cause* 1.8.9 has no offhand field/unified index; *solution*
  `@Unique ItemStack[] offHandInventory = new ItemStack[1]` + `OffhandInventoryAccess`, keep size 40;
  *verification* `VERIFIED` (M2 user-verified). Evidence: `offhand-189fix.md` §C/§I.
- `ITEM-002` (armor math): `ContainerPlayer` derives armor from `getSizeInventory()-1-k`, so a
  unified index misplaces armor; keep storage additive. `VERIFIED`.
- `ITEM-003` (NBT −106): inject `func_70442_a`/`func_70443_b`; `VERIFIED` (real playerdata `.dat`
  round-trip). Evidence: `offhand/PORTING_LOG.md` §M2.
- `ITEM-004` (death-drop/clone/clear): inject `dropAllItems func_70436_m`, `copyInventory
  func_70455_b`, `clear func_174888_l`. `PARTIALLY_VERIFIED` — death-drop user-verified;
  `copyInventory` clone "accepted on code-equivalence … direct runtime line pending". `[UNPROVEN]`.
- `ITEM-005` (GUI slot 45 + missing shield sprite): `OffhandSlotInventory` wrapper + `Slot(...,77,62)`
  at index 45; supply the absent sprite via an inventory-texture override; `@Invoker` cannot reach
  superclass members → `MixinContainer` + `OffhandContainerAccess` interface forwarder. `VERIFIED`
  (M4 user: "exactly like 1.9"). `[CONFLICT on the exact texture rectangle — §D]`.
- `ITEM-006` (held-item/third-person): wrong SRG field `field_78450_g` (equippedItemSlot, int) vs
  correct `field_78453_b`; mirror the vanilla right-hand chain and pre-set `heldItemLeft=1`.
  `PARTIALLY_VERIFIED` — third-person user-confirmed; first-person "too high/flat vs 1.9" still in
  progress. `[UNPROVEN: first-person root cause]`. Evidence: `offhand/PORTING_LOG.md` §M5.
- `ITEM-007` (coverage gaps): `storeItemStack` pickup-merge + `decrementAnimations` deferred;
  `UNVERIFIED`. Evidence: `offhand/FEATURES.md` §Deferred.
- `BUILD-015`/`MIXIN-001..008` (Mixin toolchain): no annotation processor on Gradle 2.7; CleanMix
  0.7.2 rejects classic refmaps → SRG-direct, refmap-less mixins with `remap=false`; `@Invoker`/
  `@Accessor` only resolve members declared in the target class; a mixin must never extend its own
  target. `RUNTIME_VERIFIED` (all 6 mixins apply; no refmap error). Evidence: `offhand/build.gradle`
  lines 14–21; `offhand/PORTING_LOG.md` §M2/M4.
- `API-006`/`API-007` (1.8.9fix, upstream reference 1.9+): `Minecraft.displayGuiScreen(null)`
  substitutes a fresh `GuiMainMenu`; no `PotionShiftEvent`. `API-006` has live/user evidence;
  `API-007` fix is `[UNPROVEN]` (matrix blank; "untested live"). Evidence:
  `1.8.9fix/docs/INVESTIGATION.md`; `1.8.9fix/docs/ARCHITECTURE.md`.

---

### B.5 — 1.9.4 → 1.8.9

**Mod:** Refined Storage Tree A (RS 0.7.19 on 1.9.4).

**Mapping changes / records:**

- `ENERGY-002` (RS-A): Forge Energy absent → mod-local energy + RF bridge. Evidence:
  `refined storage porting project/PORTING/ASSUMPTIONS.md` → `## Non-blocking notes`.
- `ENERGY-008` (RS-A): RF API 1.8 embedded/vendored under LGPLv3 (attribution kept). Evidence:
  `refined storage\refined storage 1.8.9\DEPENDENCIES.md`.
- `COMPAT-002` (RS-A/B): StorageDrawers API vendored (with a DROP→restore reversal). Evidence:
  `refined storage\...\ARCHITECTURE.md` vs `PORTING_STATUS.md` (`[CONFLICT §D]`).
- `COMPAT-003` (RS-A/B): MFR DeepStorageUnit integration excluded (user decision). Evidence: same.
- `COMPAT-004` (RS-A/B + AA + JEI + TE-B): JEI soft-dependency integration (plugin/categories;
  DROP then restored). Evidence: `refined storage porting project/PORTING/DEPENDENCIES.md`.
- `COMPAT-005` (RS-B/AA/DartCraft): Tesla/MCMultiPart/OpenComputers/CommonCapabilities drop decisions.
- `MODEL-024` (RS): item model FILE resolution from variant names; `#inventory` stripping;
  `accepts()` prefix; the `_smart` split is RS-specific. Evidence:
  `refined storage porting project/PORTING/PORTING_LOG.md` → Slice 5 "CUSTOM LOADER NEVER FIRED".
- `MODEL-022` (RS): a custom `StateMap` suppresses the blockstate `inventory` variant (items →
  missingno). Evidence: `refined storage porting project/PORTING/PORTING_LOG.md` → `### What was done` (Slice 2).
- `MODEL-021`/`MODEL-023` (RS): `ModelBakery.registerItemVariants` required for mesh MRLs, and
  `IModel.bake` returns `IFlexibleBakedModel` (not `IBakedModel`) on 1.8.9. Evidence:
  `refined storage porting project/PORTING/PORTING_STATUS.md` → `MESH LESSON 2026-10-09`.
- `RENDER-016` (RS-A actually; AA laser relay): `isGlobalRenderer()` absent → `RenderWorldLastEvent`.
  Evidence: `actually additions/PORTING/PORTING_LOG.md` → `## SLICE 2b` item 2.
- `BUILD-005`/`BUILD-006` (RS-B): `javap` "func_ present" is insufficient; gate on MCP-name ABSENCE
  plus a present mapped call, scanned twice (false-clean from transient reads / empty `javap`
  output). Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` → `REOBF INCIDENT #2/#3`.
- `BUILD-007` (RS-B): FG 2.1 does not reliably re-sync `src` → `build/sources`; delete
  `build/sources`+`build/classes` before `compileJava`. Evidence:
  `refined storage porting project/PORTING/PORTING_LOG.md` → `### Failure modes hit` (Slice 1).
- `TE-005`/`NET-009` (RS): chunk packets carry only `writeToNBT`; `S35` does not re-render; fix
  by persisting derived state in `write()`/`read()` and calling `markBlockRangeForRenderUpdate`.
  Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` → `DISK-NBT SYNC FIX` /
  `DRIVE RENDER FIX`.

---

### B.6 — 1.10.2 → 1.8.9

**Mods:** IC2 Classic (1.10.2 line, v2.6.800), JEI (3.14.8 / Forge 12.18.3.2254, MCP
`snapshot_20161111`).

**Mapping changes documented:**

- `Item.getRegistryName()`/`Block.getRegistryName()` return `String` → wrap in `new ResourceLocation(...)`.
  `API-009`. Evidence: `porting ic2c…/API_DELTA.md` → `### 1.31`; `JEI/PORTING/PORTING_LOG.md` → S6.

- `IForgeRegistryEntry`/`IForgeRegistry` do not exist; `OutputBuffer`/`InputBuffer` shapes are
  IC2-specific. `REG-016`. Evidence: `porting ic2c…/API_DELTA.md` → `### 1.26`.

- `MCP snapshot_20161111` → `stable_22`; the access transformer must be re-derived (4 entries
  verbatim, 2 `RenderItem` entries repathed to `renderer/entity`). `BUILD-018`/`MIXIN-014`.
  Evidence: `JEI/PORTING/STATE.md` → Phase 2; `JEI/JEI-1.8.9/src/main/resources/jei_at.cfg`.
  `[CONFLICT: "6 entries" vs 7 rules — §D]`.

- `RenderItem.renderModel` moved from `renderer` to `renderer.entity`; `mcp.MethodsReturnNonnullByDefault`
  absent; `Minecraft.IS_RUNNING_ON_MAC` → `Minecraft.isRunningOnMac`; `IChatComponent.getStyle()` →
  `getChatStyle()`; `Property.setComment(String)` → `.comment`; `KeyBinding.isActiveAndMatches(int)`
  absent; `ProgressManager.step(Class,String...)` takes a `Class`.
  JEI `PORTING_LOG.md` / `fixbatch2.ps1` / `bulk-rename.ps1`. Evidence: `JEI/PORTING/PORTING_LOG.md` → S4–S6.

- `Items`/`Blocks` renamed uppercase → lowercase fields; `ITextComponent`→`IChatComponent` etc.;
  `I18n` import path `util.text.translation.I18n` → `client.resources.I18n`.
  `API-016`; `JEI/PORTING/API_DELTA.md` → A04/A05/A06/A09.

- `FakeClientPlayer.isSpectator()` abstract; `IChunkProvider`/`WorldProvider` abstract methods;
  `player.dropItem(ItemStack,boolean)` → `(Item,boolean)`. `JEI/PORTING/PORTING_LOG.md` → S6.

- **Event getters absent (fields).** `API-010`. `JEI/PORTING/PORTING_LOG.md` → S4/S6;
  `porting ic2c…/API_DELTA.md` → `### 1.16`, `### 1.19`, `### 1.13`, `### 1.26`.

- **`getRecipes()` for brewing** — see §D conflict (present vs absent).

**Records (IC2C 1.10.2):**

- `RENDER-011` (IC2C/AE1): multi-pass renderers — port every pass (two-pass cable/controller/
  machine). Evidence: `porting ic2c…/PORTING/RENDERING.md`; `AE-1.8.9/PORTING/RENDERING.md`.
- `RENDER-012` (AE1/Thermal): coplanar overlays / meter seams z-fight → panel + overlay or
  explicit eps. Evidence: `AE-1.8.9/PORTING/STATE.md` → Slice 3a fix 2(b).
- `MODEL-007` (IC2C): bake keyed by blockstate location (`"cable"→"cableBlock"`).
- `REG-006` (IC2C 1.10.2): eager server-side `ModelResourceLocation` array → `NoClassDefFoundError`;
  use `Object[]` + lazy construction in `@SideOnly(CLIENT)` methods.
- `BUILD-017` (JEI + IC2C/BuildCraft/AA/TE): dev-environment log noise (binary patch/signature,
  console appender, offline version-check `JsonSyntaxException`) is expected and must be
  whitelisted, not treated as build failure. Evidence: `JEI/PORTING/PORTING_LOG.md` → `## Known bugs` 10/11.
- `ITEM-018` (JEI): no `ItemColors`/`BlockColors` → `getColorFromItemStack`/`colorMultiplier`;
  JEI's world-independent limitation is an accepted deviation. Evidence:
  `JEI/PORTING/API_DELTA.md` → A15/A22; `JEI/PORTING/PORTING_LOG.md` → behavioral deviation 6.
- `API-009` (JEI/IC2C): `getRegistryName()` String across 6 JEI files (`compile1.log`).
- JEI `PORTING_LOG.md` → S5: brewing reimplemented on metadata potions (`getOutput` BFS).

---

### B.7 — 1.11.2 → 1.8.9

**Mods:** Refined Storage Tree B (RS 1.4.21), Actually Additions (r110, fork base r26).

**Mapping changes documented:**

- **Capabilities:** `common.capabilities.*` exists, but the item-handler capability is registered
  and **never attached to players**; wrap the player inventory (`new PlayerMainInvWrapper(...)`).
  `ENERGY-007`/`GUI-006`. Evidence:
  `refined storage porting project/PORTING/PORTING_STATUS.md` → `GRID SHIFT-PULL FIX`.
- **Energy:** mod-local energy + RF-1.8 bridge (Option A); `EnergyStorageAdv` decoupled subclass.
  `ENERGY-002`/`ENERGY-010`. Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` →
  `RF SKEW FIX`; `actually additions/PORTING/API_DELTA.md`.
- **Text/hand/sound APIs:** `net.minecraft.util.text.*` absent → `IChatComponent`/`ChatComponent*`;
  `EnumHand`/offhand absent; `SoundEvent` absent → string names. `API-002`/`API-016`.
  Evidence: `actually additions/PORTING/ASSUMPTIONS.md` → `## Cross-version API facts`.
- **Registry/asset `snake_case` debate:** FEATURE_LEDGER requires mass rename to snake_case +
  `FMLMissingMappings`; `ASSUMPTIONS.md` later "REVOKED — user curates". `REG-014`/`TE-014`.
  `[CONFLICT §D]`. Evidence: `actually additions/PORTING/ASSUMPTIONS.md` → `## Naming decision`.
- **`MOD_ID` case bug:** the 1.8.9 fork's `ModUtil.MOD_ID` is `"ActuallyAdditions"` (capitalised)
  while lang keys use lowercase (`MOD_ID_LOWER`); mixing them breaks localisation. `API-004`.
  Evidence: `actually additions/PORTING/PORTING_LOG.md` → `## SLICE 1b`.
- **`isGlobalRenderer()` absent → `RenderWorldLastEvent`** (AA laser relay). `RENDER-016`.
  Evidence: `actually additions/PORTING/PORTING_LOG.md` → `## SLICE 2b` item 2.
- **Laser/relay per-endpoint TESR rejected → `RenderWorldLastEvent`.** Same record; the first
  TESR approach was removed. Evidence: `actually additions/PORTING/PORTING_LOG.md` → SLICE 2 vs SLICE 2b.

**Records (RS-B):**

- `BUILD-002` (IC2C + RS-B): FG 2.1 `:reobfJar` inside `gradlew build` can silently no-op; run an
  **explicit** `gradlew reobfJar` before every deploy. `RUNTIME_VERIFIED` failure
  (`AudioManagerClient.<init>` `NoSuchMethodError`). Evidence: `ic2 classic/KNOWN_ISSUES.md` →
  `## Build hygiene`; `refined storage porting project/PORTING/PORTING_STATUS.md` → `REOBF INCIDENT #3`.
- `BUILD-003`/`BUILD-004` (IC2C/RS-B): MIXED jars from stale incremental state; `runServer`/
  `runClient` repack (rewrite unmapped). Solution: reobf after every run, deploy before smoke.
  `RUNTIME_VERIFIED`.
- `BUILD-005`/`BUILD-006`/`BUILD-007` (RS-B): see B.5.
- `NET-009`/`TE-005`/`TE-010` (RS-B): chunk packets only `writeToNBT`; persist derived state;
  `markBlockRangeForRenderUpdate`. Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md`.
- `ENERGY-003` (RS-B/TE-B): cross-mod RF-API classpath clash removes `EnergyStorage.setCapacity(int)`
  (AA ships newer RF 1.8.9R1.2.0B1). `RUNTIME_VERIFIED` (FATAL NoSuchMethodError). Evidence:
  `PORTING_STATUS.md` → `RF SKEW FIX`.
- `ENERGY-004` (RS-B): RF interface hierarchy inversion makes `instanceof IEnergyReceiver` false;
  declare all three (`IEnergyHandler`, `IEnergyReceiver`, `IEnergyProvider`). Evidence:
  `PORTING_STATUS.md` → `RF SINK FIX`.
- `ENERGY-005` (TE-B, `[WORKAROUND]`): reflection fallback used `getField()` on protected fields
  instead of `getDeclaredField()`. Evidence: `archive/thermal series/FIX_SUMMARY.md` §Issue/§Root cause.
- `ENERGY-006` (AA/TE-B): energy NBT restored before capacity → clamp-on-load data loss. Evidence:
  `PORTING_STATUS.md` §6.
- `COMPAT-004` (AA/RS-B): JEI soft-dependency integration. `COMPAT-006`: `isModLoaded` + guarded
  stubs (reflection/no-op). Evidence: `actually additions/PORTING/ARCHITECTURE.md`.
- `GUI-006`/`GUI-008` (RS-B): `ITEM_HANDLER_CAPABILITY` not attached to players → wrap
  `PlayerMainInvWrapper`; `SlotItemHandler` reads its field directly (override all six slot ops).
  Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` → `GRID SHIFT-PULL FIX` /
  `DISK MANIPULATOR FREEZE FIX`.
- `MODEL-024` (RS-B): `_smart` split and variant-name file resolution.
- `API-002` (AA/RS-B): no `isEmpty()`/`EMPTY`; RS's `RSUtils.isEmpty`; the allowlist script
  misfired on qualified calls (documented repeated mistake). Evidence:
  `refined storage porting project/PORTING/PORTING_LOG.md` line 34.

---

### B.8 — 1.12.2 → 1.8.9

**Mods:** OpenBlocks (1.7.4/0.11.4 from MC 1.12.2), Friendly Chests (upstream version `NOT STATED`),
Baubles (1.5.2 as shipped in `Baubles 1.12.2`).

**Mapping changes documented:**

- **No `getStateForPlacement`; placement is `onBlockPlaced` + `onBlockPlacedBy`.** FreeM
  Chests `ARCHITECTURE.md` §3; `PORTING_LOG.md` → `## Session 2`.
- **`onNeighborBlockChange(World,BlockPos,IBlockState,Block)` has no `fromPos`.** Same.
- **Bounds via `setBlockBoundsBasedOnState(IBlockAccess,BlockPos)`; no AABB fields.** Same.
- **`getLockableContainer(World,BlockPos)` replaces `getContainer(...)`; no `allowBlocking` param.** `TE-006`.
- **`hasWorldObj()` replaces `hasWorld()`; no capabilities/DataFixers in 1.8.9.** `TE-006`; Friendly
  Chests `ARCHITECTURE.md` §3.
- **Meta uses 3D `getIndex()`; `createBlockState(): BlockState` (class renamed 1.9+); trapped chest
  is `new BlockChest(1)`.** Friendly Chests `ARCHITECTURE.md` §3.
- **`util.math.BlockPos` → `util.BlockPos`; `IBlockSource` has no `getBlockState`.** Friendly Chests
  `PORTING_LOG.md` → `## Session 3`.
- **`FMLLaunchHandler.isDeobfuscatedEnvironment` absent → `Launch.blackboard`.** Same.
- **`IChunkProvider.getLoadedChunk` absent → `ChunkProviderServer chunkExists + provideChunk`.**
  Same; also JEI/`API-016`.
- **`WorldEvent` exposes a `world` field, no `getWorld()`.** `API-010`.
- **`onBlockAdded` = `func_176213_c` on 1.8.9 (differs from 1.12.2's `func_180633_a`).**
  Friendly Chests `PORT_STATUS.md`.
- **`TileEntity.field_145847_g` is the raw `blockMetadata` field (needs an AT).** `MIXIN-011`.
- **1.12.2 `SoundEvent` deltas: no `SoundEvent` registry; string ids + `sounds.json`.** `API-016`.
- **`ITextComponent`→`IChatComponent`, `TextFormatting`→`EnumChatFormatting`,
  `MobEffects.HASTE`→`Potion.digSpeed.id`, `MobEffects.INVISIBILITY`→`Potion.invisibility`,
  command method renames (`getCommandName`/`getCommandUsage`/`getCommandAliases`/`processCommand`).**
  Baubles `PORTING_LOG.md` → §M1b/§Command.
- **`pack.mcmeta` `pack_format` 1 for 1.8.9 vs 3 for 1.12.** Baubles `PORTING_LOG.md` → `## M1a`.
- **`ModelResourceLocation` package `net.minecraft.client.resources.model`.** Baubles `PORTING_LOG.md` → `## M3a`.
- **Per-mod ASM transformer targets from 1.12.2 do not exist on 1.8.9 (`MIXIN-009`).** Friendly
  Chests `KNOWN_ISSUES.md` item 3.
- **12.2 wrap of every `display` transform in `blockCenterToCorner` (half-block shift) absent in
  1.8.9 → 1.12.2 display numbers cannot transfer literally.** OpenBlocks `ARCHITECTURE.md` → `### Hang Glider`.
- **`DS`/1.9+ APIs unavailable (enumerated):** `EnumHand`, off-hand, `IItemPropertyGetter`,
  `IStateItem`, fluid capabilities, `Rarity`, `getArmorInventoryList`, `isInCreativeTab`,
  `ITextureAtlasSprite.setTexture`, `ISmartItemModel.getFormat`. OpenBlocks `ARCHITECTURE.md`.

**Records:**

- `API-001` (Baubles): capital-`Forge` dependency id. Evidence: `baubles/…/PORTING_LOG.md` → `### M2 fix 1`.
- `API-003` (Baubles/Friendly Chests): no `ModelRegistryEvent`; bind at end of preInit.
- `API-004` (Baubles/AA): uppercase `.lang` filenames (`en_US.lang`). Evidence:
  `baubles/…/PORTING_LOG.md` → `## M3a fix`.
- `API-005`/`GUI-001` (Baubles): `GuiContainer.drawScreen` self-dims. Evidence: `### M3b fix`.
- `API-014` (Baubles/IC2C): GUI/slot surface differences.
- `REG-012`/`ITEM-009` (Baubles): nested `AttachCapabilitiesEvent.Item` never fires.
- `ITEM-008` (Baubles): 8th bauble slot reusing the offhand/shield position (96,62).
- `REG-007`/`MIXIN-010` (Friendly Chests): `register(Class)` no-op. Evidence:
  `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 9`. `[RUNTIME_VERIFIED — "Migrated" lines]`.
- `MIXIN-009` (Friendly Chests): per-mod ASM targets absent.
- `MIXIN-011` (Friendly Chests): client metadata bug fixed via AT `TileEntity.field_145847_g`.
  Evidence: `PORTING_LOG.md` → `## Session 6`.
- `MIXIN-015` (Friendly Chests): FML coremod manifest (`FMLCorePlugin` +
  `FMLCorePluginContainsFMLMod` + `FMLAT`).
- `MIXIN-012`/`MIXIN-013`/`1.8.9fix`: coremod transformers run before FML runtime deobfuscation
  (silent no-op in production); coremod later removed ("no ASM, no coremod" preferred when an
  event reaches the interception point). `[UNVERIFIED mechanism]`; `REJECTED` removal.
- `MODEL-002` (OpenBlocks/AA): `item/generated` absent → `builtin/generated`. Evidence:
  `openblocks/…/PORTING_LOG.md` → `## 2026-09-12 — Hang Glider (ROOT CAUSE FOUND)`.
- `API-006`/`API-007` (1.8.9fix): GUI substitution / no `PotionShiftEvent`.
- Baubles `PORTING_LOG.md` → `## M3a`: `@ObjectHolder` injection after preInit (`REG-004`).

---

## §C — CROSS-DELTA / OVERLAPPING RECORDS

Records whose provenance spans several source versions, or that document a *target fact* rather
than a single mapping. Listed once with all applicable deltas.

| Record | Source versions | Deltas | Note |
|---|---|---|---|
| `BUILD-001` (toolchain pinning) | 1.5.2 / 1.7.10 / 1.9.4 / 1.10.2 / 1.11.2 / 1.12.2 | all | Forge 11.15.1.2318 + `stable_22` + FG 2.1 + Gradle 2.7 + JDK 8 |
| `BUILD-011` (deploy-before-smoke + hash) | 1.12.2/1.11.2/1.10.2/1.5.2/1.7.10 | all | Recurring ritual |
| `BUILD-016` (SHA256 evidence) | varied | all | — |
| `API-002` (`isEmpty`/`EMPTY`) | 1.12.2/1.11.2/1.10.2 | B.6, B.7, B.8 | Target fact + mapping |
| `API-010` (event fields) | 1.12.2/1.5.2/1.10.2 | B.1, B.6, B.8 | Target fact |
| `API-016` (text/potion constants) | 1.10.2/1.11.2/1.12.2 | B.6, B.7, B.8 | Target fact |
| `ITEM-011` (RenderItem vertex colours) | 1.5.2/1.11.2/1.12.2 | B.1, B.7, B.8 | Target fact |
| `ITEM-015` (`LayerHeldItem` 0.375) | 1.5.2/1.7.10 | B.1, B.3 | Target fact |
| `ITEM-017` (item-model per-meta) | 1.5.2/1.11.2/1.12.2 | B.1, B.7, B.8 | Target fact |
| `ITEM-018` (no color registries) | 1.5.2/1.10.2/1.11.2 | B.1, B.6, B.7 | Target fact |
| `RENDER-006` (GlStateManager) | 1.5.2/1.6.4/1.7.10 | B.1, B.2, B.3 | Target fact |
| `RENDER-008` (vertex formats) | mixed | all | Target fact |
| `TE-007`/`API-013` (`getWorldTime`) | 1.5.2 | B.1 | Target fact |
| `ENERGY-002` (no Forge Energy) | 1.11.2/1.9.4/1.7.10/1.5.2 | B.1, B.3, B.5, B.7 | Target fact |
| `MODEL-010` (missingno path/case) | 1.7.10/1.11.2/1.12.2 | B.3, B.7, B.8 | Target fact |
| `WORLDGEN-001..020` (worldgen parity) | 1.8.9 (brainstorming, Rust reimpl) | n/a target facts | Not a mod port; a from-scratch 1.8.9 reimplementation |

---

## §D — CONFLICTS AND `[UNPROVEN]` ITEMS (NOT RESOLVED)

Per the brief, no conflict is silently resolved; both sides are recorded and the needed
investigation stated.

1. **`Actually Additions` naming (snake_case vs revoked).**
   `FEATURE_LEDGER.md` row B1 requires a snake_case rename + `FMLMissingMappings`; `ASSUMPTIONS.md`
   `## Naming decision (REVOKED — user curates)` says no rename/no table. Records `REG-014`/`TE-014`.
   *Investigation:* confirm the current naming decision and whether a remap table was ever
   implemented (ledger still "todo").

2. **RF classpath fixes (TE-B).** `FIX_SUMMARY.md` documents a reflection fix in
   `TileMachineBase.applyClientEnergy()`; `PORTING_STATUS.md` §6 documents an `EnergyStorageAdv`
   subclass for the same `setCapacity` symptom. Records `ENERGY-005`/`ENERGY-010`.
   *Investigation:* which fix is deployed; whether both coexist.

3. **RF API collision severity.** TE Copy A `S1-D1` feared a classpath collision; `S2-D7` says
   "the collision fear was unfounded"; RS-B/TE-B (`ENERGY-003`) hit a real `setCapacity`
   `NoSuchMethodError` with AA's newer RF. Not reconciled across copies.

4. **IC2 rendering: "zero TESR" vs "machines = TESR".**
   `ic2 classic/RENDERING_MIGRATION.md` says the 1.10.2 backport has zero
   `bindTileEntitySpecialRenderer` calls; `porting ic2c…/PORTING/RENDERING.md` says
   machines/generators use TESR. `RENDER-011`.
   *Investigation:* read the actual API_DELTA/RENDERING of both trees and reconcile the scope.

5. **Extra Utilities M12/M13 verification (three-way).**
   `PORTING_STATUS.md` "All user-verified"; `FEATURES.md` "committed, unverified"; `PORTING_LOG.md`
   "In-game verification PENDING". Records `WORLDGEN-017` etc.
   *Investigation:* run the missing client verification.

6. **Extra Utilities drum roll 0 vs 170.** `PORTING_LOG.md` fix round 12 ("uses 0") vs round 13
   ("roll 0 -> 170") vs `RENDERING.md` ("carries 170"). `ITEM-014`.

7. **Extra Utilities spike render path.** `getRenderType -1` (M3) vs `3` (M3b). `RENDER-002`/`ITEM-015`.

8. **JEI brewing `getRecipes()` present vs absent.** `FEATURE_LEDGER.md` F15 "NO getRecipes()" vs
   `PORTING_LOG.md` S5 "1.8.9 registry HAS getRecipes". `API-016`-adjacent.
   *Investigation:* confirm against Forge 2318 sources.

9. **JEI AT entry count 6 vs 7.** `STATE.md`/`FEATURE_LEDGER.md` "6 entries" vs `jei_at.cfg` (7
   rules) + server log "Loaded 7 rules". `BUILD-018`/`MIXIN-014`.

10. **Refined Storage Tree A packet count 17 vs 19.** `FEATURES.md`/`ARCHITECTURE.md` "17 packets"
    vs `PORTING_STATUS.md` "19 messages". `NET-*`.

11. **Refined Storage Tree A StorageDrawers/MFR "DROPPED" vs "deployed".** `ARCHITECTURE.md` vs
    `PORTING_STATUS.md`. `COMPAT-002`/`COMPAT-003`.

12. **Refined Storage drive disks still unconfirmed.** `PORTING_STATUS.md` "still invisible in
    daylight" and "treat 'still broken' reports as possibly stale-jar". `[UNPROVEN]`.

13. **Baubles nested-attach mechanism.** `ARCHITECTURE.md` "provably never fires" vs
    `PORTING_LOG.md` "the exact Item-vs-Entity asymmetry is unresolved". `REG-012`/`ITEM-009`.
    `[UNPROVEN mechanism]`.

14. **Baubles status.** `PORTING_STATUS.md` "PORT DONE" vs `PORTING_LOG.md` "AWAITING USER TEST";
    8 slots vs upstream README "7". `ITEM-008`.

15. **offhand texture override rectangle.** `RENDERING.md` (18×18 at (76,61), 322/324 px) vs later
    note (full (75,7)-(170,78), 2531 px). `ITEM-005`.
    *Investigation:* settle which region the shipped PNG changes.

16. **offhand first-person placement.** "too high/flat vs 1.9"; first-person "rewritten
    camera-attached … logged deviations". `[UNPROVEN root cause]`. `ITEM-006`.

17. **offhand clone (`copyInventory`).** Accepted on code-equivalence only; direct runtime line
    pending. `[UNPROVEN]`. `ITEM-004`.

18. **Thermal "baked models cannot blend".** `RENDERING.md` §Energy cell vs `STATE.md` §Reference
    notes ("false; the block layer's alpha test differs"). `ITEM-011`.

19. **Thermal Expansion energy-bar count.** `ARCHITECTURE.md` §13.3 (16 indices) vs
    `PORTING_STATUS.md` §3/§13 ("bars 20-25", Cells). `API-012`.
    *Investigation:* count and index map per container.

20. **API-006/API-007 (1.8.9fix).** `ARCHITECTURE.md` "No ASM, no coremod" vs `CHANGELOG.md`
    documented coremod exception; `PotionShiftGuard` untested live (`[UNPROVEN]`). `MIXIN-012`/`MIXIN-013`.

21. **DartCraft M11 BuildCraft availability.** `M11_FEASIBILITY.md` "No BC API to compile against"
    vs `M12_FEASIBILITY.md` UPDATE "now compiles against BuildCraft 3.7.4". `WORLDGEN`-adjacent.

22. **AE1 1.8.9 artifact count/hash.** README 203 classes/415 KB vs STATE/PORTING_STATUS 213/441 KB;
    handoff hash `6C0444BD` vs `42D60FBD`. `[UNPROVEN]`.

23. **Mekanism `/mk version`, asset linter, deployment stage, P0 count.** `FEATURE_LEDGER.md` A24
    vs `PORTING_LOG.md` FIX-9; `TEST_MATRIX.md` "not yet written" vs `BUILD_AND_DEPLOY.md`
    "0 missing (372 JSON)" vs `PORTING_LOG.md` FIX-6; "4 P0" vs nine P0 rows.

24. **OpenBlocks MRL `#inventory` theory.** Fix-loop 1 claim vs fix-loop 4 "old theory is WRONG"
    (Forge strips `#.*`). `MODEL-024`.
    *Investigation:* confirm Forge `ModelBakery` `#`-stripping at 2318.

25. **OpenBlocks build vs runtime Forge version.** "we BUILD against 1722" vs runtime ground truth
    2318. `BUILD-001`.

26. **Thin-evidence / unproven extraction gaps** (from `00_INDEX.md` §6): first-probe item-model
    file-lookup cause; `StateMap`→inventory-variant mechanism (conceptual); texture-dimension rule
    not uniform; `TextureStitchEvent.Pre`/bake ordering; `GlStateManager` caching root cause;
    first baked-cable failure; `ItemCameraTransforms` is not a 1.8.9 term (the `display` block is);
    container BFS has no GUI-specific documentation; `WORLDGEN-020` exactness
    (`nextGaussian`/`MathHelper.atan2`/`f64::sin`) documentation-asserted only.

---

## Open Questions

- Which of the competing ports (Refined Storage A↔B, Thermal A↔B, IC2C 1.7.10↔1.10.2) is
  authoritative? No document reconciles them (`00_DOCUMENTATION_INVENTORY.md` §7 cross-mod row).
- For each "target-version fact" in §A: was it verified against Forge 2318 sources, or inferred
  from a 1.8.9 idiom? Records mark `[V]`/`[I]`/`[J]` variously; §A aggregates without re-verifying.
- `REG-016`: `GameRegistry.findBlock/findItem`/`Block.getBlockFromName` are marked **`[I]`
  (inferred)** in Actually Additions — not independently confirmed.
- `BUILD-022`: the single-source decompile pipeline (`joined.srg` + CSVs → SpecialSource →
  Vineflower) is `UNVERIFIED`; AE1's `tools\build_verify.ps1` is cited but absent.
- `API-012`: the TE bar-count discrepancy (16 vs 20–25) is unresolved; only "capacity first 16-bit
  split" is consistent.
- `REG-014`: whether the camelCase→snake_case `FMLMissingMappings` remap was ever implemented is a
  ledger "todo".
- The corpus has **no agent-run client test**; every client/visual claim is `USER-ATTESTED` or
  documentation-asserted.

## Investigation Needed

1. Reconcile the competing-port pairs and name one authoritative source per mod (no code merge).
2. Confirm/deny each `[UNPROVEN]` item in §D by reading the original docs and, where possible, the
   deployed artifact/source (RF fix type, offhand clone/first-person, JEI `getRecipes`, AT count,
   RS packet count, Extra Utilities M12/M13, Baubles mechanism).
3. Re-derive the 1.8.9 target-fact claims from Forge 2318 sources rather than inferred deltas
   (especially `REG-016` find* methods, `API-005` dim location, `API-003` bake ordering).
4. Establish the exact `TextureStitchEvent.Pre` / bake ordering and the texture-dimension rule
   (currently thin evidence).
5. Run the missing dedicated-server smokes and client checks (Extra Utilities M12/M13, RS drive
   disks, Baubles, Friendly Chests, OpenBlocks #8, IC2 M12, AE1 slices 4/5).
