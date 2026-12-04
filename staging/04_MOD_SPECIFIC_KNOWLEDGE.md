# 04 — MOD-SPECIFIC KNOWLEDGE

### Minecraft 1.8.9 Mod-Porting Framework — Stage 2 (Cross-Mod Analysis)

- **Date:** 2026-12-04
- **Inputs (read-only):** `staging/extractions/00_INDEX.md` + the 12 extraction files;
  `staging/_audit/_HARVEST_knowledge.md` (§F/G/K/M/N/O); `staging/_audit/_HARVEST_crosscut.md`
  (§P/Q); `staging/00_DOCUMENTATION_INVENTORY.md`; original port docs cited by the records.
- **Output:** this file, grouped **by mod**.
- **Selection rule:** records whose extraction `Applicability → Mod-specific` is a *singular
  architecture* (not "No"), plus records that the extraction files explicitly label mod-specific.
  Records marked `Mod-specific: No` are excluded; records that are *partly* mod-specific include
  only the mod-specific part here, with the general part cross-referenced to file 03.
- **Read-only:** no original document or source was modified. This is **not** final universal
  documentation. **A solution here is not claimed to transfer to any other mod.**
- **Unproven items are marked `[UNPROVEN]`.** Conflicts are listed, not resolved.

---

## 1. Actually Additions

**Architecture:** 1.11.2 r110 fork (r26 1.8.9 baseline), vendored CoFH RF API under
`src/main/java/cofh/api/energy`, camelCase r26 naming, `BlockBase` with `PropertyInteger meta`.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `REG-014` / `TE-014` | Keep r26 camelCase names + `FMLMissingMappingsEvent`/`MissingMapping.remap` for a camelCase↔snake_case rename | The camelCase/snake_case pair and the "REVOKED — user curates" decision are AA-specific; the general `FMLMissingMappings` facility is not | `[V]` present/identical; remap is a ledger "todo"; `BUILD_VERIFIED` at most | Remap table never implemented in the documented state | `actually additions/PORTING/API_DELTA.md` → `## 8`; `ASSUMPTIONS.md` → `## Naming decision (REVOKED — user curates)`; `FEATURE_LEDGER.md` row B1 |
| `API-004` | `MOD_ID` is capitalised (`"ActuallyAdditions"`); lang keys must use `MOD_ID_LOWER` | The capitalised `ModUtil.MOD_ID` is this fork's artefact; the general rule (uppercase `.lang` filenames) is file 03 §A.3 | Doc-asserted; build green | — | `actually additions/PORTING/PORTING_LOG.md` → `## SLICE 1b` |
| `COMPAT-005` | Drop Tesla + CommonCapabilities; keep others as soft deps | Drop list is AA-specific | Doc-asserted | — | `actually additions/PORTING/ASSUMPTIONS.md` |
| `COMPAT-006` | `isModLoaded` + guarded integration stubs (ExtraUtils2/JEI; reflection/no-op) | Stub targets are AA-specific; the pattern is general | Doc-asserted | — | `actually additions/PORTING/ARCHITECTURE.md` |
| `RENDER-016` | Laser relay: per-endpoint TESR **removed**; use a `RenderWorldLastEvent` handler | The laser-relay is AA's; the general fact (`isGlobalRenderer()` absent) is file 03 §A.4 | `USER-ATTESTED`; first TESR approach reverted | — | `actually additions/PORTING/PORTING_LOG.md` → `## SLICE 2` vs `## SLICE 2b` item 2 |
| `WORLDGEN-018` | Lush caves (cascading) + black quartz ore worldgen | Mod worldgen is inherently mod-specific | `[UNPROVEN]` (source-derived parity; no 1.11.2 run) | Cascade bug noted upstream | `actually additions/PORTING/PORTING_LOG.md` |
| `ENERGY-002` | Replace Forge Energy with the vendored CoFH RF `IEnergyStorage` | AA's vendored RF copy is AA-specific (the *absence* of Forge Energy is general) | Doc-asserted | Licence/attribution | `DEPENDENCIES.md`; `ASSUMPTIONS.md` |
| `ITEM-018` | (JEI, not AA) world-independent colours | — | — | — | see §8 |

---

## 2. Applied Energistics 1 (AE1)

**Architecture:** AE1 rv14.dev2; 1.5.2→1.8.9 port (`AE-1.8.9`) + independent 1.6.4→1.7.10 port
(`port-1.7.10`). Four metadata multi-blocks; two-pass cable rendering; interface re-declaration.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `RENDER-011` | Cable is **two passes**: 0.11 coloured core + 0.18 `MECable` sleeve (`isCovered`); port every pass | Pass geometry/`isCovered` are AE's; the general rule "port every pass" is file 03 | `USER-ATTESTED` (client fixes 2–5) | client retest pending in places | `AE-1.8.9/PORTING/PORTING_LOG.md` → "Client fix 2" Root cause |
| `RENDER-012` | Controller meter seam → panel + overlay coplanar; opaque composited `controllerfront.png` | Trim/controller art is AE's | Client fixes recorded | — | `AE-1.8.9/PORTING/STATE.md` → Slice 3a fix 2(b)(c) |
| `TE-008` / `API-015` | `getEffectiveSide()` to fix single-player grid (server smoke passed while single-player broken) | The grid/controller symptom is AE's; the general side rule is file 03 §A.2 | `RUNTIME_VERIFIED` ("Root-cause fix 3b-4") | — | `AE-1.8.9/PORTING/STATE.md` → `## Root-cause fix 3b-4` |
| `BUILD-010` (AE1 limb) | An interface re-declaring a vanilla-inherited method (`getWorld` → `func_145831_w`) throws `AbstractMethodError` in production | Route through the correct owner; dev smokes cannot catch it | `RUNTIME_VERIFIED` (`AbstractMethodError`) | — | `AE-1.8.9/PORTING/STATE.md` → "Crash fix 3b-5" |
| `NET-003` (1.7.10 limb) | One central tick-drained network dispatcher (1.7.10 has no server `addScheduledTask`) | Target is 1.7.10 (reference only) | Doc-asserted | — | `ae1\port-1.7.10\PORTING\ARCHITECTURE.md` lines 78–84 |
| `TE-009` | Guard unloaded chunks (`ChunkProvider.chunkExists` + lazy rebuild) in `validate()` | Cable/neighbour-probing specifics | Doc-asserted | — | `ae1\port-1.7.10\PORTING\PORTING_LOG.md` → "Client fix 3-3" |
| Metadata orders | `blockMultiA/B/C`, `blockWorld` meta meanings preserved; cell NBT keys `it/ic/#n/@n/PF/...`; energy cell 200,000 ME; controller buffer 10000, drain `6 + cables/16` | Source-preservation specifics | `USER-ATTESTED` | Asset namespace is `appeng` though mod id is `AppliedEnergistics` | `AE-1.8.9/PORTING/STATE.md`; `PORTING_LOG.md` → "Slice 4" |

`[UNPROVEN]`: AE1 1.8.9 README artifact count/hash conflicts (203 classes/415 KB vs 213/441 KB;
`6C0444BD` vs `42D60FBD`). AE1 permission "Not stated" (`ASSUMPTIONS.md` §6).

---

## 3. Baubles

**Architecture:** Baubles 1.5.2 (as shipped in `Baubles 1.12.2`) → 1.8.9; Forge player capability
(`BaublesContainer`, an `ItemStackHandler`); item opt-in via `IBauble` capability; ships **8** slots
vs upstream 7.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `ITEM-008` | Ship 8 slots (`BAUBLE_SLOTS=8`, `RING(1,2,7)`, `TRINKET(0..7)`, `SlotBauble(7)` at (96,62)), reusing the offhand/shield position | Deliberate mod-specific deviation; upstream README still says 7 | `VERIFIED` (user-directed) | Old 7-slot NBT loadability "verified by inspection", not runtime | `baubles/…/ARCHITECTURE.md` §adaptations item 2; `FEATURES.md` row 1; `PORTING_STATUS.md` §Known issues |
| `ITEM-009` / `REG-012` | Subscribe to the **parent** `AttachCapabilitiesEvent` and filter `instanceof Item` (nested `.Item` subscription never fired in this port) | The `CAPABILITY_ITEM_BAUBLE` attach is Baubles'; mechanism is event-level | `PARTIALLY_VERIFIED` (probe-driven; user re-test pending) | **Root mechanism unresolved**; docs contradict ("provably never fires" vs "unresolved") | `baubles/…/PORTING_LOG.md` → `### M2 fix 2`; `ARCHITECTURE.md` §adaptations item 3 |
| `ITEM-010` / `REG-013` | Unchecked `(T)` cast instead of `Capability.cast()` | The general fact is in file 03 §A.3; the record's Baubles use is incidental | `VERIFIED` | — | `baubles/…/PORTING_LOG.md` → `### Pre-verified for M2` |
| `API-014` (limb) | `GuiContainer` protected-field reflection with `stable_22` names; 3-arg `drawButton`; `onPickupFromSlot` void | The exact reflection names are stable_22, not Baubles-specific | `BUILD_VERIFIED`; compile caught the void-return memory error | client check pending at the entry | `baubles/…/PORTING_LOG.md` → `### GUI` |
| `API-003`/`REG-004` | No `ModelRegistryEvent`; `@ObjectHolder` injection after preInit → `GameRegistry.findItem` in preInit | General facts (file 03 §A.2/§A.4); Baubles' `ItemRing.RING` is the worked example | `BUILD_VERIFIED` | "AWAITING USER TEST" at that entry | `baubles/…/PORTING_LOG.md` → `## M3a` |
| `API-005`/`GUI-001` | Drop the explicit `drawDefaultBackground()` (1.8.9 `GuiContainer` self-dims) | General fact; Baubles' inventory GUI is the example | Screenshot evidence; "identical to vanilla" | not committed at the entry ("retest") | `baubles/…/PORTING_LOG.md` → `### M3b fix` |
| Mod-only gotchas | Equip/unequip sound silent (`ITEM_ARMOR_EQUIP_DIAMOND` absent); binding-curse armor lock dropped (no curses); offhand/shield slot dropped | 1.8.9 lacks these; mod-specific accepted losses | `USER-ATTESTED` | accepted, not bugs | `FEATURES.md`; `PORTING_LOG.md` → §ItemRing/§Container |

`[CONFLICT]`: status "PORT DONE" vs `PORTING_LOG.md` "AWAITING USER TEST"; `FEATURES.md` "All
user-verified" qualified by rows that are only "code-verified"; 8 vs 7 slots vs upstream README.

---

## 4. BuildCraft

**Architecture:** BuildCraft 3.7.4 (1.5.2 / Forge 7.8.1.738) → 1.8.9; module-prefixed registry
names + client `IStateMapper`; ISBRH replaced by baked `ISmartBlockModel` + unlisted `PipeData`.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `MODEL-008` / `REG-015` | Module-prefixed registry names (`buildcraft|energy:engineBlock`) vs clean asset domain require a client `IStateMapper` | The `BuildCraft|Core` module-prefix scheme is BuildCraft's; the lowercase-name rule is general | `BUILD_VERIFIED` (`javap`/smoke) | exact `GameRegistry.findBlock` behaviour on module-prefixed ids not quoted | `BuildCraft porting/…/API_DELTA.md` → slice 7 notes 1/14/27/34 |
| `ENERGY-009` | Shaded `buildcraft.api.power` namespace preserved for cross-mod interface identity (TE-A) | The shaded BuildCraft power API is BuildCraft/TE-A-specific | `[CONFLICT]` later reverted per `S2-D7` ("collision fear was unfounded") | not resolved | `thermal expansion classic/…/PORTING_LOG.md` `S1-D1` vs `S2-D7` |
| `WORLDGEN-019` | Oil/spring worldgen + oil-field biomes; numeric biome-id collisions relocated 160/161 → 126/127 with write-back | BuildCraft oil-specific | `USER-ATTESTED` | — | `BuildCraft porting/…/API_DELTA.md` → Behavioral Adaptations 3/8 |
| Reworked 1.5.2 renderers | `PipeRendererFluids`/`RenderTank`/`RenderRefinery`; frame/chute → `FrameModel` (baked) + `RenderHopper`/`ModelFrustum` (TESR); static pipes → baked `PipeModel` + unlisted `PipeData` | Pipe/tank/refinery geometry is BuildCraft's | `USER-ATTESTED` (client passes) | — | `SLICE9C…`; `SLICE9_TRANSPORT_INVESTIGATION.md`; `SLICE12_frame_pipe_style_summary.txt` |
| `ITEM-015` (limb) | Do not double-apply the 0.375 scale; use render type 3 for machine blocks | General fact; BuildCraft's engine/tank/refinery are the worked examples | `RUNTIME_VERIFIED` (`S3-F4-1`) | `-1` drops digging particles | `BuildCraft porting/…/API_DELTA.md`; `thermal expansion classic/…/PORTING_LOG.md` `S3-F4-1` |
| Preserved source bugs (9) | Deliberately **not** fixed: `RedstonePowerProvider.writeToNBT` calls `super.readFromNBT`; `ClassMapping` iterates `unsignedByteFields`; `EntityLaser.readEntityFromNBT` swaps head/tail Y/Z; `EntityPowerLaser` empty data-watcher; `PipeTransportLiquids.PipeSection.writeToNBT` reads `in[...]`; `PipeRenderState.clean()` misses `plugMatrix`; `RenderLaser.doRender` `setAngles(45,180)`; `PipePowerWood.getIconIndex`; `PipeItemsClay.getIconIndex` returns `PipeLiquidsClay` sprite | These are BuildCraft 3.7.4 source bugs preserved for fidelity; **do not "fix"** | Doc-asserted ("preserved") | Not verified bug-for-bug (no 1.5.2 client) | `API_DELTA.md` slice notes; `ASSUMPTIONS.md` A23/A25; `FEATURE_LEDGER.md` row 364 |
| `API-013` (limb) | `getTotalWorldTime()` for `SafeTimeTracker`/pump/`PipeTransportPower.step()` | The general time-source rule is file 03; BuildCraft's timers are the instances | `BUILD_VERIFIED` + smoke | — | `BuildCraft porting/…/API_DELTA.md` → Slice 7 notes 18/30 |
| `REG-005` (limb) | `getCombinedLight` routed via `CoreProxy.getPackedLight` (server-stripped method) | BuildCraft's light-sampling code is the example; the mechanism is general | `BUILD_VERIFIED` | — | `BuildCraft porting/…/API_DELTA.md` → Slice 7 note 32 |

---

## 5. DartCraft

**Architecture:** DartCraft Beta 0.1.20 (1.5.2) → 1.8.9; milestone-based; engine reworked to TESR,
infuser/frame baked multi-element models; Thermal-Expansion GUI tab framework reused.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `TE-017` | Ghost-tile purge: `Chunk.setBlockState` auto-creates an empty tile shadowing a restored one → `removeTileEntity` after `setBlockState` before install + `updateContainingBlockInfo()` | DartCraft chest-box handling | `VERIFIED` (C1 user PASS) | — | `DartCraft-1.8.9/docs/PORTING_LOG.md` → "2026-09-20 — ghost-tile hunt" |
| `GUI-004` | Use the **real** Thermal Expansion 1.8.9 CoFH tab framework, not a hand-rolled `GuiTab` | The TE tab framework copy is DartCraft-specific | User rejected the self-contained `GuiTab` (C13 updated) | — | `DartCraft-1.8.9/docs/KNOWN_ISSUES.md` C13 |
| `COMPAT-005`/`COMPAT-006` | Guarded compat stubs (`bluedart.compat` + `BCCompatTiles`); BC references isolated so no-BC boot works | Stub targets are DartCraft's | `RUNTIME_VERIFIED` (`NoClassDefFoundError: TileForceEngineBC` fixed) | reflection drift assumed | `DartCraft-1.8.9/docs/PORTING_LOG.md` → "2026-12-03 — M12 Phase B" |
| `NET-008` | Legacy numeric ids as payload → use fresh discriminators; registration order | The "legacy ids as payload" trick is DartCraft-specific | Doc-asserted | — | `DartCraft-1.8.9/docs/M03_FEASIBILITY.md` → `§2` |
| Mod numbers | Engine store 25000, cycle energy 250, `energyPerProcess = fuel.mod × throttle.mod`, 25-tick piston; infuser 11 slots, tank 10000, energy 25000 @ 5 MJ/t; tome points thresholds 96/270/600/1020/1440/2400 → tiers 1-7; wrench dismantleables decoded | Faithful-port numbers | `USER-ATTESTED` | `[UNPROVEN]` shimmer ~95% residual (#7) | `DartCraft-1.8.9/docs/M08_FEASIBILITY.md` `§1.1`; `M04_FEASIBILITY.md` `§2` |
| Mod-only gotchas | IC2 EU power partly unported (`ic2.api.item.Items` gone → `IC2Items`); `enchant`/`ENCHANT` stable; `registerTESRItemStack` dead for per-stack renders (`SOURCE_MAP.md` `M02`) | DartCraft's power/machine specifics | Doc-asserted | #6 power APIs open | `DartCraft-1.8.9/docs/KNOWN_ISSUES.md` #6 |

`[CONFLICT]`: M11 "no BC API" vs M12 UPDATE "compiles against BuildCraft 3.7.4"; M01–M07 "DONE" vs
`TESTING.md` "AWAITING".

---

## 6. Extra Utilities

**Architecture:** Extra Utilities 1.2.12 (1.7.10) → 1.8.9; spike/drum custom geometry; JSON models +
`ModelBakeEvent` install handlers; embedded RF API.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `ITEM-014` / `RENDER-014` | Third-person roll 170 for asymmetric full blocks; a vertically symmetric model (drum) correctly uses roll 0 | The spike/drum models are the instances; "asymmetric→170, symmetric→0" is **empirical** | `VERIFIED` (doc) | No general formula; `[CONFLICT]` drum roll 0 vs 170 in the log | `extrautilities-1.8.9/PORTING_LOG.md` → M3h / M15 fix round 13; `RENDERING.md` → `## Drum (M15)` |
| `ITEM-016` / `RENDER-009` | Dark inventory items → unshaded white item quads (no per-quad diffuse opt-out in 1.8.9) | The spike model is the instance; general rule in file 03 §A.4 | `PARTIALLY_VERIFIED` | "only unverified-at-runtime link" (EU M3e) | `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3i` |
| `API-008` | `getPickBlock` returns canonical `ItemStack(itemSpike,1,0)` (+ ench NBT); drops keep full meta | Spike/enchant NBT handling is EU's; the strict-match hook itself is general | `USER-ATTESTED` ("user-verified fixed") | exact hook source not quoted | `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3k` |
| `WORLDGEN-017` | Ender Lily End-dimension worldgen + dungeon loot | EU-specific | `[UNPROVEN]` (M10 verification pending) | — | `extrautilities-1.8.9/PORTING_LOG.md` → M10 |
| `TE-015` | Drum comparator = `amount*14/capacity` floor + 1; capacities 256,000 mB (iron) / 65,536,000 mB (bedrockium) | EU drum formula | Doc-asserted | — | `extrautilities-1.8.9/PORTING_LOG.md` → M15 |
| `TE-011` (limb) | NBT keys `tank`/`capacity`/`item_no`/`item_i`/`Size`; sneak-wrench/stick pickup gesture | EU/OpenBlocks-specific NBT keys | Doc-asserted | — | `extrautilities-1.8.9/PORTING_LOG.md` → M3l/M15 |
| `NET-006` | "`sendUsePacket` dropped" (server runs the same path) — EU Ender Lily | Listed under "Unverified Assumptions"; DON'T promote | `[UNPROVEN]` | — | `extrautilities-1.8.9/PORTING_LOG.md` → M10b |
| `COMPAT-009` | Multipart parts and integration hooks intentionally omitted | EU-specific scope decision | Doc-asserted | — | `extrautilities-1.8.9/ARCHITECTURE.md` lines 53–57 |
| Preserved quirks | `arrayContain` self-compare; `getMaxSlots` returns 1728 both branches; `ItemSorter` self-compare; Ender-Lily leaves drop at ALTAR pos; `getNerfVisor` both branches 1.0; `itemSorter` missing-return; `->|` XU2 spike construction shades; `ExtraUtils|Rain`/`XU|Flying` PlayerPersisted keys | EU source quirks preserved per §5 | Doc-asserted | — | `extrautilities-1.8.9/PORTING_LOG.md` → M2/M11/M12 |

`[CONFLICT]`: M12/M13 three-way verification; file-count 430 vs ~450 vs 484; spike `getRenderType`
−1 vs 3; drum roll 0 vs 170; network "first and only" vs "second use".

---

## 7. IC2 Classic (both lines)

**Architecture:** two independent ports — `ic2 classic\` (1.7.10, JAR 1.2.6) and
`porting ic2c to 1.8.9 project\` (1.10.2, v2.6.800). Custom raw-Netty network stack
(`FMLIndexedMessageToMessageCodec`, no `SimpleNetworkWrapper`); sprite-sheet `SubIcon` pipeline.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `RENDER-020` | Baked-cable prototype **rejected in-game**; keep TESR (`c5bc977` reverts `e317d7d`) | IC2 cables specifically | `REJECTED` | Later the 1.10.2 backport adopted `ISmartBlockModel` for cables/machines (`RENDERING_MIGRATION.md`), flagged a risk | `ic2 classic/M04_CABLE_BAKED_MODEL_FEASIBILITY.md` → `§I verdict C` |
| `REG-006` | Client-only `ModelResourceLocation` array → keep `Object[]` + lazy construction in `@SideOnly(CLIENT)` methods | The `Object[]` workaround pattern is IC2's; mechanism general | `BUILD_VERIFIED`; "rev1 smoke crash" cited | exact crash text not quoted | `porting ic2c…/PORTING/API_DELTA.md` → `### 1.31` |
| `REG-016` | `OutputBuffer.writeForgeEntry`/`InputBuffer.readForgeRegistryEntry` for 1.8.9 registry interfaces; enchant by `effectId` | The `OutputBuffer`/`InputBuffer` shapes are IC2's | `[V]` in the delta; `BUILD_VERIFIED` | — | `porting ic2c…/PORTING/API_DELTA.md` → `### 1.26` |
| `ITEM-012` | `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally; only a **negative** result means no tint | IC2 quantum armour is the instance; general rule in file 03 §A.3 | `PARTIALLY_VERIFIED` (retest pending) | — | `ic2 classic/PORTING_LOG.md` 2026-11-30 |
| `TE-020` | Missing base `TileEntityBlock` registration causes NBT save failure | IC2 `TileEntityBlock` hierarchy | `BUILD_VERIFIED` (audit) | roots in a source bug | `porting ic2c…/PORTING/AUDIT.md` #8 |
| `API-015` (limb) | `!isSimulating()`/`getEffectiveSide()` to fix single-player machine facing/GUIs | The IC2 `isRendering`/`isSimulating` shape is IC2's; general rule file 03 §A.2 | `RUNTIME_VERIFIED` (internal test + `javap`) | — | `porting ic2c…/PORTING/API_DELTA.md` → `### 1.11` |
| `MODEL-007` | Bake keyed by blockstate location (`"cable"` → `"cableBlock"`) | The string pair is IC2's; general rule file 03 §A.4 | `BUILD_VERIFIED` | — | `ic2 classic/PORTING_LOG.md` → M10 polish 2b |
| Mod-specific structures | Sprite-sheet `SubIcon extends TextureAtlasSprite` + custom `IBakedModel`; `baubles.api`/CraftGuide API bundled inside the JAR; `FloatingTickCount`/jetpack via `Platform.resetPlayerInAirTime`; `MCP axis isVertical/isHorizontal` swapped; 84 TEs/34 block classes/55 GUIs (1.7.10) | IC2 architecture | `USER-ATTESTED` | `[CONFLICT]` cursor invisible in IC2 GUIs still open | `ic2 classic/ARCHITECTURE.md`; `PROVENANCE.md`; `porting ic2c…/PORTING/STATE.md` |

`[CONFLICT]`: "zero `bindTileEntitySpecialRenderer`" (ic2 classic authority) vs "machines = TESR"
(1.10.2 RENDERING); M12 Phase A "no code, no smoke" vs KNOWN_ISSUES "Phase B code-complete"; M10
"ACCEPTED" vs TESTING "USER RETEST PENDING"; last-deployed jar hash.

---

## 8. JEI (Just Enough Items)

**Architecture:** JEI 3.14.8 (1.10.2 / Forge 12.18.3.2254, MCP `snapshot_20161111`) → 1.8.9;
ASM annotation-scan plugin discovery; no blocks/items/worldgen; **uncommitted**, no git repo.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `BUILD-018`/`MIXIN-014` | Re-derive the access transformer from `snapshot_20161111` → `stable_22` (4 entries verbatim, 2 `RenderItem` entries repathed to `renderer/entity`) | The exact AT entries are JEI's; 4 `GuiContainer` + 1 `GuiTextField` + 2 `RenderItem` | `BUILD_VERIFIED` | `[CONFLICT]` "6 entries" vs 7 rules / log "Loaded 7 rules" | `JEI/PORTING/STATE.md` → Phase 2; `JEI/JEI-1.8.9/src/main/resources/jei_at.cfg`; `fml-server-latest.log` |
| `ITEM-018` | No `ItemColors`/`BlockColors`; JEI's colours are world-independent only | JEI's world-independence is a mod-specific accepted deviation | `VERIFIED` (declared deviation) | — | `JEI/PORTING/API_DELTA.md` → A15/A22; `PORTING_LOG.md` → behavioral deviation 6 |
| `COMPAT-004` | JEI plugin/categories integration (a dependency for other ports) | The plugin/category shapes are each port's | `BUILD_VERIFIED`; all 26 test rows `untested` | uncommitted; slice 7 outstanding | `JEI/PORTING/FEATURE_LEDGER.md` F10; `STATE.md` |
| Mod-specific facts | No `PotionType`/`PotionUtils`; `Item.getRegistryName()` String (6 files); `FakeClientPlayer.isSpectator()` abstract; `IChunkProvider` stub completion (4 iterations); `Minecraft.isRunningOnMac`; `Property.comment`; `CommandEvent.exception` | JEI backend details | `BUILD_VERIFIED` (green) | `[CONFLICT]` `getRecipes()` vs absent; `[UNPROVEN]` MP transfer/cheat | `JEI/PORTING/PORTING_LOG.md` → S4–S6; `compile1.log` |

---

## 9. Mekanism

**Architecture:** Mekanism 1.7.10 + original author's unreleased 1.8.9 branch; continuation/repair;
MCMultiPart (not ForgeMultipart); dominant bug class = client-only types in server-loaded classes.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `REG-001`/`REG-002`/`REG-003` | Move client-only state mappers/model fields out of common `@ObjectHolder`/item classes into client proxies | The `IStateMapper`/`ModelResourceLocation` symbols are Mekanism's; the mechanism (force-load/`SideTransformer`) is general (file 03 §A.2) | `SERVER_VERIFIED` (server-log: invalid-side patterns gone); three crash reports | Not gameplay-verified | `mekanism/PORTING/API_DELTA.md` → `### Server path…`, `### FML SideTransformer rules`; `PORTING_LOG.md` FIX-1/FIX-2 |
| `REG-017`/`TE-001` | Remove the two duplicate TE lines from `CommonProxy.registerSpecialTileEntities()` (duplicate existed upstream; hidden on client because `ClientProxy` overrides without `super()`) | Class names/ids are Mekanism's | `SERVER_VERIFIED` (`Done (…)`) | — | `mekanism/PORTING/PORTING_LOG.md` → `## FIX-3` |
| `ENERGY-001`/`BUILD-013` | New `cofhapi` source set so the cofh RF API is both compile-visible and shipped/runtime | The exact `cofh.api.energy` dependency is Mekanism's; technique general | `RUNTIME_VERIFIED` (server loads past TE loads) | — | `mekanism/PORTING/PORTING_LOG.md` → `## BUILD-3` |
| `BUILD-012`/`BUILD-014` | `file://` local Maven mirror (`localrepo` with MCMultiPart 1.0.9_47 + JEI 2.28.18.186); `options.encoding='UTF-8'` | Mirror artifacts are Mekanism's; patterns general | `BUILD_VERIFIED` | — | `mekanism/PORTING/PORTING_LOG.md` → `## BUILD-1/2` |
| `NET-007`/`GUI-003` | Schedule the GUI update on the main thread (`Minecraft.getMinecraft().addScheduledTask(...)`) for `GuiTeleporter.updateButtons` | The `GuiTeleporter` bug is Mekanism's; the pattern is general | `USER-ATTESTED` (P0-7 user-verified) | — | `mekanism/PORTING/PORTING_LOG.md` → `## FIX-7` |
| `TE-002` | `shouldRefresh` returns true on stored identity-property change + `TileEntityMessage` sync | The property-exclusion list (`facing`/`active`/`recipe`) is Mekanism-specific | `USER-ATTESTED` (P0-8) | — | `mekanism/PORTING/PORTING_LOG.md` → `## FIX-8` |
| `COMPAT-001` | Delete `etc/core/dependancies.info` (obsolete ForgeMultipart auto-download); 1.8.9 uses MCMultiPart | Mekanism-specific stale file | Doc-asserted | — | `mekanism/PORTING/PORTING_LOG.md` → `## FIX-4` |
| `NET-010`/RISK-1 | `PartSidedPipe`/`Gas`/`InfuseType` client-only members remain a monitoring risk | Mekanism classes | `[UNPROVEN]` ("have not crashed so far; to be verified") | — | `mekanism/PORTING/PORTING_LOG.md` → "Open / deferred" |
| Mod-specific leftovers | `scala.actors.threadpool.Arrays` import (FIX-5); `Teleporter.png`/`Teleporter-ctm.png` case rename + `asset-lint.ps1` (FIX-6); Dropbox/update/donator removal (FIX-9) | Mekanism code | `USER-ATTESTED` | — | `mekanism/PORTING/PORTING_LOG.md` FIX-5/6/9 |

`[CONFLICT]`: asset linter existence; `/mk version` present vs removed; deployment stage; "4 P0" vs
nine P0 rows; `Development.md` still says 1.7.10; crash reports load the "not deployed" `MekanismAll` jar.

---

## 10. Offhand Backport

**Architecture:** vanilla 1.9 mechanic → 1.8.9 via MixinBooter 11.17 / CleanMix 0.7.2; SRG-direct,
refmap-less mixins; additive storage (does not reindex `InventoryPlayer`).

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `ITEM-001`/`ITEM-002` | `@Unique ItemStack[] offHandInventory = new ItemStack[1]` + `OffhandInventoryAccess`; keep `getSizeInventory()` = 40 (armor math `getSizeInventory()-1-k`) | The offhand field/index are Offhand-specific; the armor-math constraint is 1.8.9-general | `VERIFIED` (M2 user) | — | `offhand-189fix.md` §C/§I; `offhand/ARCHITECTURE.md` §1.8.9 adaptations |
| `ITEM-003` | NBT slot id −106 (unsigned 150); inject `func_70442_a`/`func_70443_b` | The 150/−106 id is a 1.9 convention; offhand-specific | `VERIFIED` (playerdata `.dat` round-trip) | mixin config changed over the project | `offhand/PORTING_LOG.md` → §M2 |
| `ITEM-004` | Inject `dropAllItems func_70436_m`, `copyInventory func_70455_b`, `clear func_174888_l` | Offhand-specific | `PARTIALLY_VERIFIED` (death-drop user; clone code-only) | `[UNPROVEN]` clone; invisible death-drop root cause unknown | `offhand-189fix.md` §C/§O |
| `ITEM-005` | 1-slot `OffhandSlotInventory` wrapper + `Slot(...,77,62)` at container idx 45; supply the missing shield sprite via inventory-texture override; `MixinContainer` + `OffhandContainerAccess` forwarder (because `@Invoker` cannot reach superclass members) | The shield sprite and slot are 1.9; offhand-specific | `VERIFIED` (M4 user: "exactly like 1.9") | `[CONFLICT]` texture rectangle (18×18 vs full 1.9 block) | `offhand/PORTING_LOG.md` → §M4; `RENDERING.md` §M4 |
| `ITEM-006` | Mirror the vanilla right-hand render chain; pre-set `heldItemLeft=1`; correct SRG field `field_78453_b` (not `field_78450_g`) | Offhand-specific; 1.8.9 has a single-hand chain | `PARTIALLY_VERIFIED` (third-person user; first-person in progress) | `[UNPROVEN]` first-person "too high/flat vs 1.9" | `offhand/PORTING_LOG.md` → §M5 |
| `BUILD-015`/`MIXIN-001..008` | SRG-direct, refmap-less mixins (`remap=false`); `@Invoker`/`@Accessor` only resolve target-class members; a mixin must never extend its own target; config `package` must be a dedicated subpackage | The exact SRG targets are offhand/framework-specific; the toolchain constraint (no AP on Gradle 2.7, CleanMix refmap format) is general for the stack | `RUNTIME_VERIFIED` (all 6 mixins apply) | tied to CleanMix 0.7.2 | `offhand/build.gradle` lines 14–21; `offhand/PORTING_LOG.md` §M2/M4 |
| `ITEM-007` | Deferred: extend `hasItemStack`/`clearMatchingItems`/`storeItemStack` + `decrementAnimations` | Consequence of additive storage | `UNVERIFIED` | explicitly deferred | `offhand/FEATURES.md` §Deferred |

---

## 11. OpenBlocks

**Architecture:** OpenBlocks 1.7.4/0.11.4 (from MC 1.12.2) → 1.8.9; **per-feature local equivalents**
instead of an OpenModsLib port; build target Forge 1722 / runtime 2318.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `ITEM-013` (limb) | Tank survival: stash live TE NBT in `harvestBlock` and prefer it in `getDrops` | The tank NBT-stash drop is OpenBlocks-specific | "fixed" (root cause of the *empty* drop "unknown statically") | `[UNPROVEN]` | `openblocks/OpenBlocks-1.8.9/docs/PORTING_LOG.md` → Tank fix loop 6 |
| `TE-011` (limb) | Container contents persist on pickup (NBT keys + gesture) | OpenBlocks/Extra Utilities-specific | `USER-ATTESTED` | — | `openblocks/…/PORTING_LOG.md` |
| Hang Glider | Body rotation conjugated into `RenderLivingEvent.Pre`; `getGliderFor(thePlayer)` instead of a stack-identity scan; partial-tick 1.0 + match SRG `func_147046_a` | Glider-specific ASM-equivalence | `USER-ATTESTED` (#4/#7 closed) | `[UNPROVEN]` survival hand-hiding "exact mechanism unproven" | `openblocks/…/PORTING_LOG.md` → Hang Glider fix loops |
| Tank/Vacuum Hopper/Fan | `BlockContainer` render type `-1` → `3`; lazily-baked textures stitched at `TextureStitchEvent.Pre`; `TankFrameModel`/smart wrappers at `ModelBakeEvent`; Fan switched to the 1.8.X Techne/TESR approach (user-authorized exception) | Feature-specific geometry | `USER-ATTESTED` | Fan root cause "NEVER isolated"; `[CONFLICT]` historical 1.8 branches must NOT be consulted vs a user-authorized Fan exception | `openblocks/…/PORTING_LOG.md`; `ARCHITECTURE.md` |
| Mod-only gotchas | Item models bake in preInit (first bake before `init()`); `models/item/generated.json` absent → `builtin/generated`; `block/block` absent; ITEM format 5th `PADDING_1B`; `addCollisionBoxesToList` no offset; `EnumHand`/offhand absent; `Minecraft.timer` private (partial ticks via `RenderTickEvent`) | OpenBlocks features | `USER-ATTESTED` | build 1722 vs runtime 2318 | `openblocks/…/ARCHITECTURE.md`; `PORTING_LOG.md` |

`[CONFLICT]`: `ARCHITECTURE.md` `## Open` lists items later closed; `PORT_STATUS.md` "no open
problems" vs `KNOWN_ISSUES.md` #8 "not user-verified"; MRL `#inventory` theory superseded.

---

## 12. Friendly Chests

**Architecture:** private 1.8.9 backport from MC 1.12.2 (upstream version `NOT STATED`); coremod
(`ASMHandler` + `IASMClassTransformer` + 3 vanilla transformers); type-aware blockstate
`facing | type<<2`.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `REG-007`/`MIXIN-010` | Instance `@SubscribeEvent` methods + `register(new ChestMigrationHandler())` (a `Class` registration registers nothing) | The handler class is Friendly Chests'; the mechanism is general (file 03 §A.2) | `RUNTIME_VERIFIED` ("Migrated 2+6+3+7+… = 22" on a clean fixture) | — | `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 9`, `## Session 11` |
| `MIXIN-009` | 1.12.2 per-mod ASM transformer targets (Atum ×5, Quark ×3, Lootr, CarryOn) have no 1.8.9 targets | The specific mods are Friendly-Chests-specific | Doc-asserted | — | `Friendly-Chests-1.8.9/docs/KNOWN_ISSUES.md` item 3 |
| `MIXIN-011` | Client metadata bug fixed with an AT on `TileEntity.field_145847_g` (raw `blockMetadata`) because client `getBlockMetadata()` returns render-stripped meta (TYPE bits removed) | The field/class are vanilla; the AT rule set is Friendly-Chests-specific | `USER-ATTESTED` (Session 6, Session 12) | — | `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 6` |
| `MIXIN-015` | Coremod manifest: `FMLCorePlugin` + `FMLCorePluginContainsFMLMod` + `FMLAT` | The plugin class/cfg are Friendly-Chests-specific | Doc-asserted | `[CONFLICT]` `ARCHITECTURE.md` §5 "NOT yet implemented" vs `PORT_STATUS.md` implemented | `Friendly-Chests-1.8.9/docs/` |
| `REG-010` | Public `@Mod` constructor (FML `JavaAdapter` needs it) | Self-inflicted, not a port issue | Runtime crash then fix | — | `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 4` |
| `TE-002` (limb) | Non-vanilla TEs need `shouldRefresh` (a TYPE-only change would wipe inventory) | Friendly Chests' `BlockChest` subclasses | Doc-asserted | `correctFacing`/`shouldRefresh`/client `StateMap` explicitly open | `Friendly-Chests-1.8.9/docs/KNOWN_ISSUES.md` |
| Mod-specific gotchas | Type-aware merge `facing \| type<<2`; `IChestMatchable` default `Block.isEqualTo`; trapped chest `new BlockChest(1)`; `onBlockAdded`=`func_176213_c` | Friendly Chests | Doc-asserted | upstream version `NOT STATED` | `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §1/§3 |

---

## 13. Refined Storage (Tree A & Tree B)

**Architecture:** two independent trees — A (RS 0.7.19 / 1.9.4), B (RS 1.4.21 / 1.11.2). RF bridge;
capability grid; smart models with a `_smart` split.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `MODEL-024` | Blockstates point at `disk_drive_smart`/`disk_manipulator_smart`; `accepts()` prefix handling; the `_smart` split is RS-specific | The `_smart` naming is RS's; the general variant-file rule is file 03 | `BUILD_VERIFIED`; bake verified end-to-end | — | `refined storage porting project/PORTING/PORTING_LOG.md` → Slice 5 "CUSTOM LOADER NEVER FIRED" |
| `MODEL-022` | A custom `StateMap` suppresses the blockstate `inventory` variant → item missingno | RS model strategy | `BUILD_VERIFIED` | mechanism conceptual only (thin evidence) | `refined storage porting project/PORTING/PORTING_LOG.md` → `### What was done` (Slice 2) |
| `MODEL-021`/`MODEL-023` | `registerItemVariants` required for mesh MRLs; `IModel.bake` returns `IFlexibleBakedModel` | RS meshes | `BUILD_VERIFIED` | — | `PORTING_STATUS.md` → `MESH LESSON 2026-10-09` |
| `ENERGY-003`/`ENERGY-004`/`ENERGY-010` | Decouple from cofh (`EnergyStorageAdv`); declare `IEnergyHandler`+`IEnergyReceiver`+`IEnergyProvider` | RS-B energy integration | `RUNTIME_VERIFIED` (FATAL NoSuchMethodError; `instanceof` fix) | `[CONFLICT]` TE-B uses a different fix for the same symptom | `PORTING_STATUS.md` → `RF SKEW FIX` / `RF SINK FIX` |
| `GUI-006`/`GUI-008` | Wrap the player inventory (`new PlayerMainInvWrapper(player.inventory)`) since 1.8.9 never attaches the item-handler capability to players; override all six `SlotItemHandler` ops | The two handler classes are RS's; the general fact is file 03 §A.3 | `RUNTIME_VERIFIED` (grid shift-pull) | — | `PORTING_STATUS.md` → `GRID SHIFT-PULL FIX` / `DISK MANIPULATOR FREEZE FIX` |
| `TE-005`/`TE-010`/`NET-009` | Persist freshly-computed disk state in `write()`/`read()`; `markBlockRangeForRenderUpdate` from `onDataPacket` | The `hasKey` guards / derived-state keys are RS-specific | `RUNTIME_VERIFIED` (documented) | drive disks **still unconfirmed** `[UNPROVEN]` | `PORTING_STATUS.md` → `DISK-NBT SYNC FIX` / `DRIVE RENDER FIX` |
| `COMPAT-002`/`COMPAT-003` | StorageDrawers vendored API; MFR DeepStorageUnit excluded | RS/user decisions | Doc-asserted | `[CONFLICT]` DROP→restore; DROPPED vs deployed | `refined storage/…/ARCHITECTURE.md`; `PORTING_STATUS.md` |
| `BUILD-002..007` | Reobf iron gate; `javap` MCP-absence; delete stale build dirs | The incidents are RS-B; the toolchain rules are general | `RUNTIME_VERIFIED`/`BUILD_VERIFIED` | 4 reobf incidents | `refined storage porting project/PORTING/STATE.md` |
| Mod inventories | A: 20 blocks/10 items/18 TEs/17 GUIs; B: 497 `.java`/840 files, 33 block/30 item classes, 27 containers/25 GUIs/30 packets | RS-specific | Doc-asserted | `[CONFLICT]` A packet count 17 vs 19 | `refined storage/…/PORTING_STATUS.md`; `STATE.md` |

`[CONFLICT]`: A↔B same target/different source with no authority; drive disks unconfirmed;
Tree A "Port complete" vs per-milestone "gameplay test pending".

---

## 14. Thermal Expansion (Copy A & Copy B)

**Architecture:** two independent ports — A = TE Classic 2.4.6.0 + CoFH Core 1.5.2.5 (1.5.2);
B = Thermal Series 1.7.10R4.1.5 (4.1.5) (1.7.10). CoFH RF energy; baked machine models.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `API-011` | CoFH `setTagInfo` helper updated after `stackTagCompound` became private | The CoFH helper is TE/CoFH-specific; the private-field fact is general | `BUILD_VERIFIED` (grep) | — | `thermal expansion classic/…/API_DELTA.md` → `## General (all slices)`; `archive/thermal series/ARCHITECTURE.md` → `### 13.1` |
| `API-012`/`GUI-005`/`NET-005` | 16-bit capacity-first split (TE index map 0=canAccess, 1+2=capacity, 3+4=energy, …) | The index map is TE's; the short-truncation fact is general | `RUNTIME_VERIFIED` (harness at 120000 RF) | `[CONFLICT]` bar count 16 vs 20–25 | `archive/thermal series/ARCHITECTURE.md` → `### 13.3`; `thermal expansion classic/…/PORTING_LOG.md` `S31` |
| `RENDER-021` | F3+A TESR flicker → baked two-pass `BakedMachineModel` over `ExtendedBlockState` | Thermal machine trim is the instance; general fact in file 03 §A.4 | `PARTIALLY_VERIFIED` | `[CONFLICT]` "baked models cannot blend" vs "false" | `archive/thermal series/RENDERING.md` → `§R5` |
| `RENDER-012` (limb) | Fluid-machine running face: per-type transparent window +1 texel overlap, flush CUTOUT frame, recessed SOLID fluid, 0.5 UV insets, transparent-RGB-flooded art | The binding recipe is TE's | `USER-ATTESTED` (user-verified 2026-09-22) | — | `archive/thermal series/RENDERING.md` → `§R5b` |
| `ENERGY-005` | Reflection fallback used `getDeclaredField()` (not `getField()`) for protected energy fields | TE-B cofh `EnergyStorage` mismatch | Doc-asserted | `[CONFLICT]` vs `EnergyStorageAdv` subclass fix for the same symptom | `archive/thermal series/FIX_SUMMARY.md` |
| `ENERGY-006`/`ENERGY-010` | Own `EnergyStorageAdv` subclass; keep capacity-first load; macro to avoid clamp-on-load | TE-B | Doc-asserted | — | `PORTING_STATUS.md` §6 |
| `ENERGY-009` (Copy A) | Shaded BuildCraft power API preserved | TE-A/BuildCraft MJ energy; differs from Copy B (RF) | `[CONFLICT]` reverted per `S2-D7` | — | `thermal expansion classic/…/PORTING_LOG.md` `S1-D1`/`S2-D7` |
| Mod-specific gotchas | Energy cell/tesseract 12-quad hollow shell; core UVs from `CCModel.generateBlock`; `PowerProviderAdv.configure` verbatim; source `getRenderType 2` chest path; `getMetaFromState` bijective 0–7 (constant-0 collapsed states → chunk corruption) | TE/CoFH specifics | `USER-ATTESTED` | — | `archive/thermal series/…`; `thermal expansion classic/…` |

`[CONFLICT]`: A↔B different sources; Copy A slice 6 "awaiting" vs "CLOSED"; Copy B "no feature may
begin until Pulverizer" vs thirteen machines committed; two different RF fixes.

---

## 15. Tinkers' Construct + Mantle

**Architecture:** 1.7.10 → 1.8.9; one feature (knapsack/armor GUI) implemented/deployed; Mantle
embedded as source.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `RENDER-006` (limb) | Convert all ported GUI rendering to `GlStateManager` (do not copy raw `GL11`/`OpenGlHelper`) | The specific files are Tinkers'; the mechanism (1.8.9 caches GL state) is general | `USER-ATTESTED` | `[UNPROVEN]` ghost icons / blue tint flash | `tinkers construct/BACKPORT_STATUS.md` → `§Testing` Round 3 |
| Mod-specific | `getSlotTexture` returning `ItemArmor.EMPTY_SLOT_NAMES[armorType]` mirroring `ContainerPlayer$1`; `drawPlayerOnGui` `setRenderShadow` + `prevRotationYawHead`; `InventoryEffectRenderer.updateActivePotionEffects` shifts `guiLeft` +60 | Tinkers/vanilla-SRG specifics | Doc-asserted | `[UNPROVEN]` knapsack GUI persistence/death drops | `tinkers construct/BACKPORT_STATUS.md` → `§Investigation` 134–177 |
| `MODEL-014` (limb) | Same texture file registered twice orphans the first sprite | The general rule is file 03; Tinkers' material textures are the instance | `BUILD_VERIFIED` | — | `thermal expansion classic/…/RENDERING.md`; `archive/thermal series/…` |

---

## 16. 1.8.9fix (Legacy Fixer)

**Architecture:** a client-side 1.8.9 fix mod (not a port); two event fixes (world-join flicker,
no-potion-shift); a held-item coremod built then **removed**.

| Record | Specialised solution | Why it does NOT generalise | Verification | Limitations | Citation |
|---|---|---|---|---|---|
| `API-006` | Swap the transient `GuiMainMenu` for a neutral `JoinHoldScreen` via `GuiOpenEvent` (no ASM) | The exact hold screen is this mod's remedy; the vanilla substitution is general (file 03 §A.6) | `RUNTIME_VERIFIED` (live-test addendum 2026-09-13) | multiplayer edge cases documented as unaffected but not exhaustively tested | `1.8.9fix/docs/INVESTIGATION.md` → `## 1/6/7/9` |
| `API-007` | `PotionShiftGuard`: `InitGuiEvent.Post` + `TickEvent.ClientTickEvent END` + `ObfuscationReflectionHelper` (`guiLeft`/`field_147003_i`, `xSize`/`field_146999_f`, `searchField`/`field_147062_A`) | The `PotionShiftGuard` is this mod's; the missing event is general | `[UNPROVEN]` ("untested live"; matrix blank) | edge cases unknown | `1.8.9fix/docs/ARCHITECTURE.md` → `## Runtime behavior` |
| `MIXIN-012`/`MIXIN-013` | Coremod transformers run before FML runtime deobfuscation (silent no-op in production); coremod later removed ("no ASM, no coremod" preferred when an event reaches the interception point) | The held-item transformer is 1.8.9fix-specific and was removed | `[UNPROVEN]` mechanism; removal `REJECTED`/done | `[CONFLICT]` "No ASM, no coremod" vs retained coremod history | `1.8.9fix/docs/CHANGELOG.md`; `CHECKPOINTS.md` |

---

## Cross-mod mod-specific gotchas that appear only once

These are documented in exactly one port and must not be promoted:

- **BuildCraft:** 9 deliberately preserved source bugs (see §4) — do **not** "fix" them.
- **DartCraft:** engine/infuser GUI uses the real TE tab framework; ghost-tile purge is
  chest-box-specific.
- **Extra Utilities:** XU2 spike construction shades; drum capacities; preserved quirks; "sendUsePacket
  dropped" is listed as an unverified assumption.
- **IC2 Classic:** sprite-sheet `SubIcon` pipeline; bundled `baubles.api`/CraftGuide; MCP
  `isVertical`/`isHorizontal` swapped; baked cable rejected (then re-attempted via `ISmartBlockModel`).
- **Mekanism:** duplicate TE existed upstream; `scala.actors.threadpool.Arrays` leftover; CTM case
  renames; `PartSidedPipe`/`Gas`/`InfuseType` risk.
- **OpenBlocks:** per-feature local equivalents instead of an OpenModsLib port; Fan exception to the
  "no historical 1.8 branches" rule.
- **Refined Storage:** `_smart` blockstate split; `EnergyStorageAdv`; player-inventory wrapping.
- **Thermal Expansion:** 12-quad hollow cell/tesseract shell; `getMetaFromState` bijective 0–7
  (constant-0 collapsed states → chunk corruption); fluid-machine running-face recipe.
- **Baubles:** 8th slot; silent equip sounds; no curse lock.
- **Friendly Chests:** per-mod ASM targets absent; AT on `TileEntity.field_145847_g`.
- **JEI:** AT 6-vs-7 entries; ASM annotation-scan plugin discovery; world-independent colours.
- **Tinkers':** `getSlotTexture` mirroring `ContainerPlayer$1`.

---

## Open Questions

- For every record above, was the "why it does not generalise" judgement **stated by the docs** or
  inferred by this analysis? It is inferred from the docs' `Applicability → Mod-specific` field and
  the cited architecture; it is not itself independently tested.
- Several "mod-specific" records are only *partly* so (the mechanism is general, the symbols are
  mod-specific). The general part is in `03_VERSION_SPECIFIC_KNOWLEDGE.md`; do not read the
  mod-specific framing as a universal rule.
- Which of the competing ports (RS A/B, Thermal A/B, IC2C 1.7.10/1.10.2) is authoritative is
  unreconciled — a mod-specific record may describe a *superseded* implementation.
- The corpus contains **no agent-run client test**; every mod-specific client/visual fix is
  `USER-ATTESTED` or documentation-asserted.

## Investigation Needed

1. For each mod-specific "preserved quirk"/"preserved bug", confirm it is intentional (DartCraft,
   BuildCraft, Extra Utilities) and not a port defect.
2. Resolve the per-mod conflicts flagged inline (RS drive disks + packet count; Thermal RF fix + bar
   count + "baked models cannot blend"; Extra Utilities M12/M13 + drum roll; Baubles status +
   attach mechanism; IC2 TESR claim; OpenBlocks MRL theory + build/runtime Forge; JEI `getRecipes`
   + AT count).
3. Determine whether any mod-specific solution that *looks* like a workaround (reflection energy
   fallback `ENERGY-005`, offhand `copyInventory`, `sendUsePacket` dropped, `PotionShiftGuard`) is
   actually required or is an unverified assumption.
4. Re-read the originating per-mod docs to confirm each mod's upstream/permission status before any
   reuse (Friendly Chests `NOT STATED`; Baubles/Extra Utilities no LICENSE; AE1 "Not stated";
   embedded APIs need attribution).
5. Do not promote any mod-specific solution to a framework rule without independent verification
   in a second mod.
