# Extraction — Rendering / TESR / baked models (prefix `RENDER-`)

Scope: reusable rendering knowledge for a universal Minecraft 1.8.9 mod-porting framework, extracted
read-only from per-mod audit reports and original port documents. Every record cites an exact path +
heading. Nothing here is treated as runtime-verified unless the source says it was user/client verified.
Where the documentation does not establish a root cause, the template's "Root cause not established in
the documentation." line is used verbatim.

Cross-cutting framing (repeated in many sources): 1.8.9 has **no custom block render types** and no
`ISimpleBlockRenderingHandler`; static geometry must be baked models (JSON or programmatic
`IBakedModel`), dynamic geometry must be a TESR or an `ISmartBlockModel` over `ExtendedBlockState`.
— `staging\_audit\buildcraft.md` §K.1; `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Strategy summary.

---

# RENDER-001 — Static geometry uses baked models; dynamic/neighbour geometry uses TESR or smart model
## Origin
- Original mod: Extra Utilities; Thermal Expansion (classic 1.5.2 and archive 1.7.10); OpenBlocks; IC2 Classic
- Original Minecraft version: 1.7.10 / 1.5.2 / 1.12.2 / 1.10.2 (per source)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318, MCP stable_22)
- Source document: `extrautilities-1.8.9\RENDERING.md`; `archive\thermal series\RENDERING.md`; `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`
- Relevant section: `# Rendering — Magnum Torch` (line 3); `## Global 1.7.10 rendering architecture`; `## Strategy summary`
## Problem
Which 1.8.9 rendering path (baked JSON, programmatic baked model, or TESR) preserves each source feature's behaviour.
## Root Cause
1.8.9 removed `ISimpleBlockRenderingHandler` / `IItemRenderer` / per-feature `renderId*` registration; static axes-aligned geometry should be baked, dynamic/runtime geometry must be a TESR.
## Incorrect Approaches
- Converting a TESR to baked rendering for performance alone is explicitly forbidden: "never convert a TESR to baked rendering for performance alone (master §11)". — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §intro.
## Correct Solution
- "Decision: baked block/item JSON models, no TESR" for static axis-aligned geometry (repeated per module). — `extrautilities-1.8.9\RENDERING.md` line 3.
- Retain TESR only for animated overlays: enchanted-spike glint, angel-ring wings, Strongbox lid, Tank fluid column, Tesseract portal effect, Cache overlay. — `extrautilities-1.8.9\RENDERING.md` `## Spikes (M3)`/`## Angel Ring wings (M14)`; `archive\thermal series\RENDERING.md` `## Global 1.7.10 rendering architecture`.
- IC2 1.10.2 backport strategy table: static metadata cube blocks → baked; neighbour-dependent (cables, scaffolds, fences) → dynamic/smart; machines/generators with moving parts → TESR; flat items → baked `BasicItemModel`. — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Strategy summary.
- The 1.8.9 replacements are "baked `IBakedModel` + `blockstates` variants (+ `ISmartBlockState`/`ExtendedBlockState` where per-face state needed) + `ItemOverride`/`ItemColors` for NBT items; retain `TESR` ONLY for ...". — `archive\thermal series\RENDERING.md` §Global 1.7.10 rendering architecture.
## Technical Explanation
A static block model is selected from the blockstate at chunk-mesh rebuild; per-frame behaviour cannot be read by a static baked model and requires either a smart model (state/neighbour reads via `getExtendedState`) or a TESR. `getRenderType() == 3` (MODEL) routes a block through the baked path; `== 2` is the legacy chest/TESR path.
## Applicability
- Universal: The general selection rule (static → baked; dynamic → TESR/smart model); absence of custom render types/ISBRH on 1.8.9.
- Minecraft-version-specific: 1.8.9-specific; 1.7.10 used ISBRH+`IItemRenderer`, later versions use different pipelines.
- Forge-version-specific: Verified against Forge 1.8.9-11.15.1.2318 (also 1722/1855 in some docs).
- Mod-specific: No.
## Verification
Extra Utilities: "All user-verified in game" for M1–M15 per `PORTING_STATUS.md` line 4 (documentation-asserted). Thermal archive energy-cell and dynamo closed/user-verified. IC2 backport: many slices CLIENT-VERIFIED.
## Evidence
Quoted decisions above; `extrautilities-1.8.9\RENDERING.md` line 3; `archive\thermal series\RENDERING.md` §Global.
## Limitations
"Never assume completeness from doc claims"; several Extra Utilities milestones are claimed user-verified but the audit could not re-verify (`staging\_audit\extrautilities.md` §O).

---

# RENDER-002 — `BlockContainer#getRenderType()` default is `-1` (block invisible)
## Origin
- Original mod: OpenBlocks (Tank); Extra Utilities (Trading Post); AE1 (1.5.2 controller)
- Source document: `openblocks\OpenBlocks-1.8.9\docs\ARCHITECTURE.md`; `extrautilities-1.8.9\RENDERING.md`; `staging\_audit\buildcraft.md`; `staging\_audit\ae1-189.md`
- Relevant section: `### Tank` → "Invisible-block fix (2026-09-12)"; `## Trading Post (M10c)`; buildcraft §K.1
## Problem
A placed `BlockContainer` renders nothing (invisible) while its TESR fluid/content shows.
## Root Cause
1.8.9 `BlockContainer.getRenderType()` returns `-1` (INVISIBLE) by default (VERIFIED via `javap`: `iconst_m1`); `BlockRendererDispatcher.renderBlock` only renders the baked model when `getRenderType() == 3`. — `openblocks\...\ARCHITECTURE.md` `### Tank`.
## Incorrect Approaches
- None documented for this specific issue (the fix was direct).
## Correct Solution
- Override `getRenderType()` to return `3` (MODEL). — `openblocks\...\ARCHITECTURE.md` "Fix: `BlockTank.getRenderType()` returns 3 (MODEL)."; `extrautilities-1.8.9\PORTING_LOG.md` `### M10c` ("overrode to 3, else invisible"); `staging\_audit\ae1-189.md` §K (AE1 "`Block.getRenderType()` is `-1` for `BlockContainer` unless overridden").
- Caveat: `-1` "drops digging particles" (`EffectRenderer.addBlockHitEffects`); `renderType 2` is the legacy chest path with a chest held-item transform. — `staging\_audit\thermal-expansion.md` §K.
## Technical Explanation
Render type selects the dispatcher branch. `-1` means no world geometry is produced; `3` selects the baked model; `2` is the chest/TESR branch that also affects held-item composition.
## Applicability
- Universal: Any mod sub-classing `BlockContainer` (or `TileEntity`-bearing block) on 1.8.9.
- Minecraft-version-specific: 1.8.9 (`-1` default).
- Forge-version-specific: Verified via `javap` on the 1.8.9 Forge jars.
- Mod-specific: No.
## Verification
OpenBlocks: documentation states VERIFIED via `javap`. Extra Utilities M10c user-verified in game. Thermal `-1` drops digging particles.
## Evidence
`openblocks\OpenBlocks-1.8.9\docs\ARCHITECTURE.md` "Invisible-block fix"; `extrautilities-1.8.9\PORTING_LOG.md` `### M10c`.
## Limitations
`javap` proves the bytecode value, not the visual outcome; visual result is user/client-verified per the mods.

---

# RENDER-003 — TESR-only blocks ship no blockstate; `builtin/entity` routes TEISR
## Origin
- Original mod: IC2 Classic (both ports)
- Original Minecraft version: 1.7.10 and 1.10.2
- Target Minecraft version: 1.8.9
- Source document: `ic2 classic\RENDERING_NOTES.md`; `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`
- Relevant section: `## M04 hard-won 1.8.9 TESR rules` item 4; `## Model location / bake-key rule`
## Problem
Supplying a normal blockstate model for a TESR-only block produces per-variant warnings and does not render as intended; break particles may be missing.
## Root Cause
TESR-only blocks (`getRenderType()==2`) follow the vanilla `chest` pattern and ship no blockstate file; `builtin/entity` in a blockstate resolves to a nonexistent block model and warns per variant. — `ic2 classic\RENDERING_NOTES.md` #4.
## Incorrect Approaches
- "do **not** invent a normal blockstate model just to satisfy the loader" — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Model location / bake-key rule.
## Correct Solution
- Follow the verified `builtin/entity`/TEISR routing; provide a particle-carrier blockstate **where break/sprint particles are required**. — same heading.
- OpenBlocks Fan (fix loop 2): render type 2 ships no baked model so the particle lookup fell back to the missing sprite; fixed with a `blockstates/fan.json` + a particle-only `models/block/fan.json` (safe because render type 2 provably skips the static pass). — `openblocks\...\ARCHITECTURE.md` `### Fan` (fix loop 2, 2026-09-13).
## Technical Explanation
`renderBlock` case 2 returns false without touching quads, so JSON models never leak into the TESR world path; the static pass is skipped, but the particle lookup still consults the model/blockstate, hence the particle-only carrier.
## Applicability
- Universal: Any TESR-only block needing break/sprint particles on 1.8.9.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: No.
## Verification
IC2: documented as verified rule (in-game batches). OpenBlocks: user screenshots for the fan fix.
## Evidence
`ic2 classic\RENDERING_NOTES.md` #4; `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`; `openblocks\...\ARCHITECTURE.md` `### Fan` fix loop 2.
## Limitations
The claim "render type 2 provably skips the static pass" is from the mod's own investigation, not independently re-verified here.

---

# RENDER-004 — `ISmartBlockModel`/`getExtendedState` for neighbour/state-dependent geometry
## Origin
- Original mod: IC2 Classic (cables); OpenBlocks (Tank frame, Vacuum Hopper, Fan); Thermal archive (Dynamo); BuildCraft (pipes); Refined Storage (disk drive)
- Original Minecraft version: 1.10.2 / 1.12.2 / 1.7.10 / 1.5.2 / 1.9.4 / 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `ic2 classic\RENDERING_MIGRATION.md`; `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md`; `openblocks\...\docs\ARCHITECTURE.md`; `archive\thermal series\RENDERING.md`
- Relevant section: `## Our obstacle`; `## Phase D — 1.8.9 baked machinery`; `### Tank` → "Frame connectivity"; `### R5`
## Problem
A baked model cannot read a TileEntity (facing/active/connections/fluid), so dynamic geometry that the 1.7.10/1.10.2 source rendered per-frame has no static JSON equivalent.
## Root Cause
1.8.9 `IBakedModel` has **no state argument** and no per-block world/pos context; a static baked model cannot read the TE. — `porting ic2c to 1.8.9 project\PORTING\ARCHITECTURE.md` §L (cited in `staging\_audit\ic2-classic.md` §K.3).
## Incorrect Approaches
- (A) "move facing/active into the block state (backport shape) — touches every block, NBT, network, placement" (rejected as too large). — `ic2 classic\RENDERING_MIGRATION.md` §Our obstacle.
- Converting cables to baked was tried and **rejected in-game** (see RENDER-020).
## Correct Solution
- (B) `getExtendedState` carries TE-derived sprite/geometry data as **unlisted properties**, and an `ISmartBlockModel` chooses/creates quads. No block/NBT/network changes. "Chosen (smallest correct diff; M04-proven mechanism)." — `ic2 classic\RENDERING_MIGRATION.md` §Our obstacle.
- Mechanism (verified in 1855 forgeSrc): `getActualState` → model lookup → `getExtendedState` → `ISmartBlockModel.handleBlockState(extended)`. `ExtendedBlockState(Block, IProperty[], IUnlistedProperty[])`; unlisted props do **not** expand `validStates` (no state explosion). — `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase D.
- Neighbour reads during model lookup are vanilla-sanctioned (fence precedent: `BlockFence:189-191` `getActualState` + connection bools). — same heading.
- OpenBlocks Tank uses the era mechanism for connected textures via `ISmartBlockModel` (VERIFIED via `javap`); BuildCraft uses a baked `ISmartBlockModel` + unlisted `PipeData` property. — `openblocks\...\ARCHITECTURE.md` "Frame connectivity"; `staging\_audit\buildcraft.md` §I.
## Technical Explanation
`getExtendedState` runs during chunk rebuild on the same neighbour/TE reads the TESR used; unlisted state is render-local (saves keep meta only); neighbour changes already trigger chunk rebuilds, so correctness follows invalidation for free. — `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase E.
Risk: "`getExtendedState` runs during chunk rebuild: keep it allocation-light." — `ic2 classic\RENDERING_MIGRATION.md` §Risks.
## Applicability
- Universal: The mechanism for any dynamic-geometry block that must render through the chunk pipeline.
- Minecraft-version-specific: 1.8.9 (Forge `ISmartBlockModel`).
- Forge-version-specific: Verified against 1855 forgeSrc; "`ibakedmodel` has no state argument in 1.8.9 → use Forge `ISmartBlockModel` + `getExtendedState`".
- Mod-specific: No.
## Verification
IC2 storage slice done (jar, user test pending at time of that doc); IC2 cable migration later done (jars `A0DC495D`/`C4EA90EE`). OpenBlocks TankFrameModel / Hopper model verified in-game. Thermal Dynamo built + jar-verified, pending user test. Refined Storage disk-drive smart path: bake clean + TRSR math offline, not gameplay-proven (`staging\_audit\refined-storage.md` §O).
## Evidence
`ic2 classic\RENDERING_MIGRATION.md` §Our obstacle; `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase D/E; `openblocks\...\ARCHITECTURE.md` Tank frame; `archive\thermal series\RENDERING.md` §R2.
## Limitations
Refined Storage explicitly warns some smart-path claims are "verified statically ... not in-game".

---

# RENDER-005 — Bake is keyed by blockstate location, not model location; registry name must match
## Origin
- Original mod: IC2 Classic; Refined Storage; BuildCraft
- Source document: `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`; `ic2 classic\RENDERING_MIGRATION.md`; `staging\_audit\refined-storage.md`
- Relevant section: `## Model location / bake-key rule`; `## Post-deploy regression fix`; §K.3
## Problem
A `ModelBakeEvent` installer that registers to the wrong key installs nothing; the default (often a full block or a broken model) renders.
## Root Cause
Bakes are keyed by the **blockstate/modelled state location**; `ModelBakery.registerItemVariants` is required for every mesh-returnable MRL or the item is missingno. Registering the wrong registry name (e.g. `"cable"` vs `"cableBlock"`) silently installs nothing. — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Model location/bake-key rule; `staging\_audit\ic2-classic.md` §K.3.
## Incorrect Approaches
- First cable deploy used name `"cable"`, but the registry name is `"cableBlock"`; nothing installed; user report "cables are full block". — `ic2 classic\RENDERING_MIGRATION.md` §Post-deploy regression fix.
- Refined Storage: missing `registerBlock(...)` → NPE at `ModelLoader.setCustomModelResourceLocation` because the `BuiltInModelLoader`/`GameData` block→item map is populated only by block registration. — `staging\_audit\refined-storage.md` §K #13.
- A custom `StateMap` suppresses the blockstate `inventory` variant, leaving items missingno. — same, §K #6.
## Correct Solution
- Install at the exact registered block name + blockstate MRL (e.g. `ic2:cableBlock#meta=N`) and register item variants for every mesh MRL. — `ic2 classic\RENDERING_MIGRATION.md` §Post-deploy regression fix; `staging\_audit\refined-storage.md` §K #5.
- Forge 1.8.9 bakes forge-blockstate variants under alphabetically-sorted keys; `ModelResourceLocation` matching is string-exact, so mesh/wrap strings must be alphabetical. — `staging\_audit\refined-storage.md` §K #3.
## Technical Explanation
The state-mapper collapses/rekeys states to an MRL; the bake installer must put the object at the same MRL the dispatcher looks up. A mismatched name produces no install and falls back to whatever JSON exists (or missing).
## Applicability
- Universal: Any programmatic `ModelBakeEvent` model install on 1.8.9.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9 (`ModelBakeEvent`, `StateMapperBase`).
- Mod-specific: No.
## Verification
IC2: user report + regression fix (`C4EA90EE`). Refined Storage: user-reported crash fixed.
## Evidence
`ic2 classic\RENDERING_MIGRATION.md` §Post-deploy regression fix; `staging\_audit\refined-storage.md` §K #3/#5/#6/#13.
## Limitations
None documented.

---

# RENDER-006 — `GlStateManager` use in TESRs; GL state restore; 1.8.9 lighting ON/OFF
## Origin
- Original mod: BuildCraft; IC2 Classic; Actually Additions; Extra Utilities
- Source document: `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md`; `ic2 classic\RENDERING_NOTES.md`; `actually additions\PORTING\RENDERING.md`; `extrautilities-1.8.9\RENDERING.md`
- Relevant section: buildcraft slice 6; `## M04 hard-won 1.8.9 TESR rules` item 2; `## Lighting / GL state for TESRs`; `## Spikes (M3)`
## Problem
TESR GL state differs from the source version; blindly porting newer-version GL code or leaving entity lighting on for BLOCK quads misrenders.
## Root Cause
The TESR pass runs with entity GL lighting ON, while BLOCK quads expect it OFF (lightmap only). The source may have disabled lighting; the port must restore the same state around each batch. — `ic2 classic\RENDERING_NOTES.md` #2.
## Incorrect Approaches
- "do not port newer-version GL code blindly" — `actually additions\PORTING\RENDERING.md` §Lighting/GL state.
## Correct Solution
- Use `GlStateManager`; "`GlStateManager` exposes the `GL11` push/pop/translate/rotate/scale/lighting operations." — `staging\_audit\buildcraft.md` §K.1, cit. `API_DELTA.md` slice 6.
- "Use `disableLighting` + alpha cutout around each batch, restored after (`RenderCable.preRender/postRender`)." — `ic2 classic\RENDERING_NOTES.md` #2.
- "use `GlStateManager.pushAttrib/popAttrib` where the source disabled lighting." — `staging\_audit\ae1-189.md` §K (AE1 `RENDERING.md` "Lighting / layers").
- `RenderHelper` lighting (`enableStandardItemLighting`) for item-like rendering; verify faces inside opaque blocks do not sample world light 0. — `actually additions\PORTING\RENDERING.md` §Lighting/GL state.
## Technical Explanation
`GlStateManager` tracks GL state to reduce redundant calls; TESRs that change state must use push/popAttrib (or equivalent) so subsequent rendering is unaffected. The lighting flag's initial state in the TESR pass is "on (entity)", which BLOCK quads do not want.
## Applicability
- Universal: All 1.8.9 TESRs.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: No.
## Verification
BuildCraft: slice 6 closed/client-verified. IC2: verified in-game (batches 2–7). AE1: documented.
## Evidence
`ic2 classic\RENDERING_NOTES.md` #2; `staging\_audit\buildcraft.md` §K.1; `staging\_audit\ae1-189.md` §K; `actually additions\PORTING\RENDERING.md`.
## Limitations
The internal "caches GL state" / state-coalescing behaviour is **not explicitly documented** in the audited sources; BuildCraft records only "`GlStateManager` equivalence to raw `GL11`" as an **assumption** (`ASSUMPTIONS.md` A30, cit. `staging\_audit\buildcraft.md` §H.1). Do not treat GL-state caching as verified from these docs.

---

# RENDER-007 — `FastTESR` exists in 1.8.9 but uses the `WorldRenderer` signature
## Origin
- Original mod: OpenBlocks (Tank, Fan)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `openblocks\OpenBlocks-1.8.9\docs\ARCHITECTURE.md`
- Relevant section: `### Tank` (bullet beginning "`FastTESR` EXISTS …"); `### Fan`
## Problem
Porting a 1.12.2 `FastTESR` that uses `BufferBuilder` to 1.8.9.
## Root Cause
1.8.9 `FastTESR` has the `(…, WorldRenderer)` signature rather than `BufferBuilder`. — `openblocks\...\ARCHITECTURE.md` `### Tank`.
## Incorrect Approaches
- None documented; the port is described as mechanical.
## Correct Solution
- "`FastTESR` EXISTS in 1.8.9 (VERIFIED via javap) with `(…, WorldRenderer)` signature — renderer port is mechanical (`BufferBuilder` → `WorldRenderer`; API exists: pos/color/tex/lightmap/endVertex/setTranslation all VERIFIED)." — same heading.
- Fan: `TileEntityFanRenderer` (FastTESR, `WorldRenderer` signature) renders both parts every frame. — same doc `### Fan`.
## Technical Explanation
`FastTESR` batches into a `WorldRenderer` rather than the later `BufferBuilder`; the draw API surface (pos/color/tex/lightmap/endVertex/setTranslation) exists but under the older type.
## Applicability
- Universal: Porting TESR/FastTESR between 1.12.2 and 1.8.9.
- Minecraft-version-specific: 1.8.9 cryptographic signature.
- Forge-version-specific: Verified via `javap` on the 1.8.9 forgeBin jar.
- Mod-specific: No.
## Verification
OpenBlocks Tank/Fan rendering user-verified (fan after fix loops).
## Evidence
`openblocks\OpenBlocks-1.8.9\docs\ARCHITECTURE.md` `### Tank`, `### Fan`.
## Limitations
Fan's baked model+GL-yaw first approach failed (detached blades / fixed facing); the root cause was never isolated (`### Fan` "Render-path REPLACEMENT (fix loop 1)"). Do not assume the FastTESR path was the only variable there.

---

# RENDER-008 — BLOCK quads: POSITION/COLOR/TEX/LIGHTMAP, no NORMAL; ITEM quads add NORMAL+PADDING
## Origin
- Original mod: IC2 Classic; Actually Additions; Refined Storage; OpenBlocks
- Source document: `ic2 classic\RENDERING_NOTES.md`; `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`; `staging\_audit\refined-storage.md`; `openblocks\...\ARCHITECTURE.md`
- Relevant section: `## M04 hard-won 1.8.9 TESR rules` item 1; `## Vertex / quad rules (1.8.9 — verified)`; §K #12; Tank fix loop 3
## Problem
Manually writing world TESR geometry produces world-smearing slabs/spikes; item quads thrown as "not enough data".
## Root Cause
BLOCK vertex order is POSITION, COLOR, TEX, LIGHTMAP and there is **no NORMAL element** — calling `.normal()` overwrites the POSITION. ITEM format is POSITION, COLOR, TEX, NORMAL, PADDING_1B. `UnpackedBakedQuad.Builder` must receive every required element or "not enough data" is thrown. — `ic2 classic\RENDERING_NOTES.md` #1; `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Vertex rules.
## Incorrect Approaches
- `RenderCable.quad()` wrote BLOCK vertices as `pos/tex/color/lightmap/normal` (wrong order + NORMAL), producing black slabs/horizon spikes. — `staging\_audit\ic2-classic.md` §G.1.
- OpenBlocks tank item model omitted the 5th ITEM element (PADDING_1B), causing a crash in `UnpackedBakedQuad.Builder`. — `openblocks\...\ARCHITECTURE.md` Tank fix loop 3 ("1.8.9 ITEM vertex format has a 5th PADDING_1B element (PROVED via `javap -c` on `DefaultVertexFormats`); ... every vertex needs the padding `put` too — done generically via `getElementCount()`").
## Correct Solution
- BLOCK: emit `POSITION, COLOR, TEXTURE, LIGHTMAP`; never `.normal()`. ITEM: `POSITION, COLOR, TEXTURE, NORMAL, PADDING_1B`; no LIGHTMAP. Emit every required element. — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Vertex rules.
- "IME-BLOCK quads emit ... Reference: vanilla `BlockFluidRenderer` emits `pos/color/tex/lightmap`." — `ic2 classic\RENDERING_NOTES.md` #1.
## Technical Explanation
`WorldRenderer` cycles the element index; a wrong element sequence shifts data so POSITION receives normal/tint values. For baked quads, `UnpackedBakedQuad.Builder` counts `put` calls per vertex against the `VertexFormat`.
## Applicability
- Universal: All manual 1.8.9 world/item quad emission.
- Minecraft-version-specific: 1.8.9 vertex formats.
- Forge-version-specific: Forge 1.8.9 `DefaultVertexFormats`.
- Mod-specific: No.
## Verification
IC2: fixed and verified in-game (batches). Refined Storage: documented. OpenBlocks: crash fixed.
## Evidence
`ic2 classic\RENDERING_NOTES.md` #1; `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Vertex rules; `staging\_audit\refined-storage.md` §K #12; `openblocks\...\ARCHITECTURE.md` Tank fix loop 3.
## Limitations
None documented.

---

# RENDER-009 — Per-quad diffuse: `FaceBakery` values, no per-quad diffuse opt-out; `ao=false`
## Origin
- Original mod: IC2 Classic; Extra Utilities; Thermal archive
- Original Minecraft version: 1.10.2 / 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`; `ic2 classic\RENDERING_MIGRATION.md`; `extrautilities-1.8.9\RENDERING.md`; `archive\thermal series\RENDERING.md`
- Relevant section: `## Vertex / quad rules`; `## Risks`; `## Spikes (M3)`; §R2
## Problem
Baked-model lighting differs from a per-frame TESR; source quad-shading flags have no 1.8.9 equivalent.
## Root Cause
Baked BLOCK quads use `FaceBakery` diffuse (DOWN 0.5, UP 1.0, N/S 0.8, W/E 0.6). 1.8.9 has **no per-quad diffuse opt-out** (the 1.10.2 flag Extra Utilities 2 relies on is absent). `LightUtil.renderQuadColor`/`RenderItem` overwrite baked vertex colours. — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Vertex rules; `extrautilities-1.8.9\RENDERING.md` `## Spikes (M3)`; `staging\_audit\extrautilities.md` §K.
## Incorrect Approaches
- Extra Utilities spikes: pre-shaded item quads double-darkened under GUI lights. Fix: "Item quads carry unshaded white, NOT the world shades (M3i — 1.8.9 has no per-quad diffuse opt-out ...)". — `extrautilities-1.8.9\RENDERING.md` `## Spikes (M3)`.
- Extra Utilities Drum: `RenderItem` overwrote baked vertex colours → "filled-drum-shows-empty"; fixed with `builder.setQuadColored()`/`IColoredBakedQuad` (ModelDynBucket pattern). — same `## Drum (M15)`.
## Correct Solution
- "`FaceBakery` diffuse values to preserve: DOWN 0.5, UP 1.0, N/S 0.8, W/E 0.6; use `ao=false` where the verified path needs it." — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`.
- Where the source's per-face neighbour-light path must be preserved, verify brightness parity explicitly: "Lighting: baked BLOCK quads use FaceBakery diffuse ...; our TESR currently uses per-face neighbour light. Must verify brightness parity." — `ic2 classic\RENDERING_MIGRATION.md` §Risks.
- Use `setQuadColored()` for tinted baked item quads so `RenderItem` does not overwrite them. — `extrautilities-1.8.9\RENDERING.md` `## Drum (M15)`.
## Technical Explanation
The chunk mesher applies ambient-occlusion/diffuse shading to baked quads; a source TESR that computed its own per-face shade must be reproduced with the mesher's shading (or the colours pre-encoded and preserved against `RenderItem`).
## Applicability
- Universal: Any baked conversion of a source TESR with custom shading.
- Minecraft-version-specific: 1.8.9 (absence of per-quad diffuse flag).
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: Extra Utilities spike item quads and Drum tint are mod-specific applications.
## Verification
Extra Utilities M3i/M15 user-verified. IC2 brightness parity noted as a required verification, not yet proven in the migration doc.
## Evidence
`porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Vertex rules; `extrautilities-1.8.9\RENDERING.md` `## Spikes (M3)`, `## Drum (M15)`; `ic2 classic\RENDERING_MIGRATION.md` §Risks.
## Limitations
IC2's brightness parity between its TESR (per-face neighbour light) and the new baked FaceBakery diffuse was flagged as unverified in the migration doc.

---

# RENDER-010 — Opaque TESR cells store 0 light → light per-face from the neighbour
## Origin
- Original mod: IC2 Classic (cables/machines)
- Source document: `ic2 classic\RENDERING_NOTES.md`
- Relevant section: `## M04 hard-won 1.8.9 TESR rules` item 3
## Problem
Opaque TESR block faces render black.
## Root Cause
"The center cell stores 0 light, so `getMixedBrightnessForBlock` is always black." — `ic2 classic\RENDERING_NOTES.md` #3.
## Incorrect Approaches
- None documented.
## Correct Solution
- "Light per-face from the neighbor cell in the face-normal direction (baked-quad rule)." — same heading.
- Note the contrast for cables: cables are non-opaque so the center cell holds real light and the TESR keeps center-cell light like the 1.7.10 source; machines switched to per-face neighbour light. — `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase A item 5 / "Port-introduced deltas".
## Technical Explanation
For an opaque cell the lightmap value at the block's own position is zero; the visible brightness must come from the adjacent cell along each face normal, which is exactly what the baked-quad pipeline does.
## Applicability
- Universal: TESR rendering of opaque blocks on 1.8.9.
- Minecraft-version-specific: 1.8.9 light engine.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: No.
## Verification
IC2: "all verified in-game, batches 2–7" (documentation-asserted).
## Evidence
`ic2 classic\RENDERING_NOTES.md` #3; `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase A.
## Limitations
The doc's own "verified in-game" is the mod's claim; the audit did not re-verify.

---

# RENDER-011 — Multi-pass renderers: port every pass (two-pass cable/controller/machine)
## Origin
- Original mod: Applied Energistics (1.5.2→1.8.9); Thermal archive (pulverizer/fluid machines)
- Source document: `staging\_audit\ae1-189.md`; `archive\thermal series\RENDERING.md`; `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`
- Relevant section: AE1 §G "Base ME cable missing / storage bus single-pass"; thermal `### R5`, `### R5b`; IC2 backport `## Strategy summary`
## Problem
A ported renderer shows only part of the geometry: the second render pass (sleeve, trim, fluid window) is missing.
## Root Cause
The 1.7.10/1.5.2 source used two render passes (e.g. `getRenderBlockPass()`/ISBRH second pass); porting only one pass loses the second layer. AE1 root cause: "Base ME cable missing / storage bus single-pass → two-pass 0.11 core + 0.18 sleeve". — `staging\_audit\ae1-189.md` §G.
## Incorrect Approaches
- Porting only the base pass (repeated-mistake class in AE1 §M: "Porting only one pass of a multi-pass renderer").
## Correct Solution
- Reproduce both passes. AE1: "1.5.2 cable is **two passes**: 0.11 coloured (or `MECableClear` when uncoloured) core + 0.18 `MECable` sleeve that appears only next to a non-cable node (`isCovered`)." — `staging\_audit\ae1-189.md` §K.
- Thermal machine trim pass: 1.7.10 `getRenderBlockPass()=1` trim → baked two-pass model `BakedMachineModel` over `ExtendedBlockState` sideCache: "base quads SOLID, FaceBakery trim quads TRANSLUCENT, None skipped, live re-render on updates". — `archive\thermal series\RENDERING.md` §R5 (R→D comparison R3).
- Thermal fluid-machine running face recipe (binding, user-verified): SOLID facing side = window-sized fluid quad recessed inside; CUTOUT facing side = full-face Active-frame quad flush; `canRenderInLayer` = SOLID+CUTOUT+TRANSLUCENT. — `archive\thermal series\RENDERING.md` §R5b.
## Technical Explanation
Two render passes correspond to two `EnumWorldBlockLayer`s; 1.8.9 has no dynamic-icon second pass, so the second pass must become baked translucent/cutout quads (or a smart model) driven by state.
## Applicability
- Universal: Any source renderer with `getRenderBlockPass()`/multi-pass ISBRH.
- Minecraft-version-specific: 1.8.9 (render-layer model).
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: AE cable sleeve rule and thermal trim are mod-specific.
## Verification
AE1: client fixes 2/3 deployed, awaiting retest (per AE1 audit). Thermal: user-verified 2026-09-22 (fluid faces), pulverizer user-verified.
## Evidence
`staging\_audit\ae1-189.md` §G/§K/§M; `archive\thermal series\RENDERING.md` §R5, §R5b.
## Limitations
AE1 status at audit time was "awaiting retest" — not a confirmed runtime pass.

---

# RENDER-012 — Coplanar overlays / meter seams z-fight; use panel + overlay or explicit eps
## Origin
- Original mod: Applied Energistics (1.5.2→1.8.9); Thermal classic (1.5.2→1.8.9); Thermal archive
- Source document: `staging\_audit\ae1-189.md`; `staging\_audit\thermal-expansion.md`; `archive\thermal series\RENDERING.md`
- Relevant section: AE1 §G "Controller meter seam"; thermal §G (`CF2-1`, `CF2-2`); `### R1`, `### R5b`
## Problem
A meter/trim/overlay drawn coplanar with the base face flickers (z-fighting) or draws opaque over transparent regions.
## Root Cause
Two quads on the same plane z-fight; and a trim quad using a transparent sprite can still draw opaque (brown) if emitted over the wrong face. — `staging\_audit\thermal-expansion.md` §G `CF2-1`, `CF2-2`.
## Incorrect Approaches
- Six coplanar nested cubes (thermal `CF2-1`) z-fought → fixed to one cube, one quad per face.
- AE1 controller "meter seam" → panel + overlay coplanar.
- Thermal archive R1 trim/meter: "trim/meter coplanar (eps=0, matching 1.7.10)" (the source itself was coplanar at eps=0; the port preserved it).
- Thermal archive R5b: "coplanar square fluid on a rounded hole (z-fight on the overlap fringe)" is listed among things NOT to repeat.
## Correct Solution
- Draw the overlay on a distinct plane or use the source's measured epsilon/inset. AE1: "Opaque composited `controllerfront.png`" and "panel + overlay coplanar" with a "half-texel-inset indicator" for the ME Drive front. — `staging\_audit\ae1-189.md` §G.
- Thermal R1: preserve the source `eps=0` coplanar trim/meter to match 1.7.10. — `archive\thermal series\RENDERING.md` §R1.
- Thermal R5b recipe: recessed SOLID fluid inside, flush CUTOUT frame, +1 texel overlap, 0.5 UV insets.
## Technical Explanation
Z-fighting is a depth-precision tie between coplanar quads. Where the source deliberately used coplanar overlays (eps=0), replacing it with an inset changes appearance; where the source used an inset, reproducing it avoids flicker. The brown-front case is a separate bug (a transparent sprite emitted where a face was expected), fixed by not emitting the facing-side quad.
## Applicability
- Universal: Overlay/meter rendering on any 1.8.9 baked or TESR geometry.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: AE controller/ME-drive fronts and thermal trim are mod-specific.
## Verification
AE1: client fixes deployed, awaiting retest. Thermal archive: cell user-verified; fluid-machine recipe user-verified 2026-09-22.
## Evidence
`staging\_audit\ae1-189.md` §G; `staging\_audit\thermal-expansion.md` §G; `archive\thermal series\RENDERING.md` §R1, §R5b.
## Limitations
AE1 fixes not yet confirmed at audit time.

---

# RENDER-013 — Entity renderer registration: `IRenderFactory`, register during client preInit
## Origin
- Original mod: BuildCraft; OpenBlocks; IC2 Classic
- Source document: `staging\_audit\buildcraft.md`; `openblocks\...\ARCHITECTURE.md`; `archive\thermal series\RENDERING.md`
- Relevant section: buildcraft §K.2; OpenBlocks `### Hang Glider`; thermal archive `### R11`
## Problem
An entity renders as missing/fallback or not at all.
## Root Cause
1.8.9 uses `RenderingRegistry.registerEntityRenderingHandler(Class, IRenderFactory)`, and "factories must be registered during client preInit because `RenderManager` consumes the map in its constructor." — `staging\_audit\buildcraft.md` §K.2.
OpenBlocks had to add an explicit vanilla `RenderXPOrb` binding where 1.12.2 relied on a superclass fallback: "1.12.2 registers NONE (relies on 1.12 superclass fallback); 1.8.9 gets an explicit vanilla `RenderXPOrb` binding." — `openblocks\...\ARCHITECTURE.md` XP Shower.
## Incorrect Approaches
- Relying on a later-version superclass renderer fallback (OpenBlocks XP orb).
## Correct Solution
- Register a `Render<Entity>` (or `IRenderFactory`) via `RenderingRegistry.registerEntityRenderingHandler` during client preInit. — `staging\_audit\buildcraft.md` §K.2; `openblocks\...\ARCHITECTURE.md` `### Hang Glider` ("`RenderingRegistry.registerEntityRenderingHandler`").
- For a billboard entity, port `Render<Entity>` with per-layer sprites (thermal `### R11` Florb: "1.8.9: `Render<Entity>` billboard sprite layers").
## Technical Explanation
`RenderManager` snapshots the renderer map at construction; registering after preInit is too late.
## Applicability
- Universal: Entity renderers on 1.8.9.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9 (`IRenderFactory` timing).
- Mod-specific: No.
## Verification
BuildCraft: slices client-verified. OpenBlocks: Hang Glider user-verified. Thermal Florb: NOT STARTED (stub).
## Evidence
`staging\_audit\buildcraft.md` §K.2; `openblocks\...\ARCHITECTURE.md` Hang Glider/XP; `archive\thermal series\RENDERING.md` §R11.
## Limitations
Thermal Florb entity render is `[ ] NOT STARTED`; no verified record.

---

# RENDER-014 — `RendererLivingEntity` third-person flip: vanilla block-item roll 170 (not 0)
## Origin
- Original mod: Extra Utilities (spike item M3h, drum M15)
- Source document: `extrautilities-1.8.9\RENDERING.md`; `extrautilities-1.8.9\PORTING_LOG.md`; `staging\_audit\extrautilities.md`
- Relevant section: `## Spikes (M3)`; `## Drum (M15)`; `## Milestone 15` fix round 13; §K
## Problem
An asymmetric 3D ItemBlock held in third person renders upside-down/dark (top face unlit) when its `display.thirdperson` roll is 0.
## Root Cause
"Third-person held items render inside `RendererLivingEntity`, whose model matrix includes `scale(-1,-1,1)`, so roll 0 leaves the drum inverted and its top face unlit (M15 fix round 13, vanilla `dirt.json`/spike parity)." — `extrautilities-1.8.9\RENDERING.md` `## Drum (M15)`.
## Incorrect Approaches
- M15 fix round 12 dropped the third-person 170 roll ("the drum is vertically symmetric; the verified reference port uses 0") — superseded by fix round 13 which restored roll 170. (Reported as an internal contradiction; P4 in `staging\_audit\extrautilities.md` §P.)
## Correct Solution
- Use the vanilla block-item `display.thirdperson` transform **with roll 170** (rotation [10,-45,170], translation [0,1.5,-2.75], scale 0.375), matching vanilla `dirt.json`/spike parity. — `extrautilities-1.8.9\RENDERING.md` `## Drum (M15)`; `staging\_audit\extrautilities.md` §K.
- Same for spikes: "thirdperson roll 0 → 170". — `extrautilities-1.8.9\RENDERING.md` `## Spikes (M3)`.
## Technical Explanation
The held-item matrix's Y/Z flip means the conventional vanilla block-item roll produces the intended orientation; 0 is not symmetric-equivalent for an asymmetric model because the top face ends up facing away from the light.
## Applicability
- Universal: Asymmetric 3D ItemBlock held-item transforms on 1.8.9.
- Minecraft-version-specific: 1.8.9 `RendererLivingEntity`.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: Extra Utilities spike/drum are the documented instances.
## Verification
User-verified in game (Extra Utilities M3, M15).
## Evidence
`extrautilities-1.8.9\RENDERING.md` `## Drum (M15)`; `## Spikes (M3)`; `staging\_audit\extrautilities.md` §K/P4.
## Limitations
`staging\_audit\extrautilities.md` §P4 records the roll-0 vs roll-170 statements as an unresolved intra-document contradiction.

---

# RENDER-015 — Render layers / alpha / translucency: SOLID/CUTOUT/TRANSLUCENT; item quads stock src-alpha
## Origin
- Original mod: Extra Utilities; Thermal classic; OpenBlocks
- Source document: `extrautilities-1.8.9\RENDERING.md`; `extrautilities-1.8.9\PORTING_LOG.md`; `staging\_audit\thermal-expansion.md`; `openblocks\...\ARCHITECTURE.md`
- Relevant section: per-module `Layer:` lines; `## Milestone 1` item 12, `## Milestone 4` item 3; §K; Tank fix loop 3
## Problem
Transparent texture texels render opaque white, or a CUTOUT block shows white seams.
## Root Cause
Render layer must be set (`getBlockLayer()=CUTOUT`) or transparent sprite texels render opaque (SOLID). — `staging\_audit\extrautilities.md` §K (cit. `## Milestone 1` item 12; `## Milestone 4` item 3).
## Incorrect Approaches
- SOLID layer with a transparent-trim sprite → opaque white seams (Extra Utilities M4, M10a; same mistake documented twice, §M).
- Baked JSON has no per-layer alpha; alpha must be baked into PNGs. — `staging\_audit\extrautilities.md` §K.
## Correct Solution
- "Render layers: SOLID = opaque, CUTOUT = cutout, TRANSLUCENT = blending." — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Textures/UV.
- 1.8.9 blends item quads with stock src-alpha in hand and GUI; bake alpha directly. — `staging\_audit\extrautilities.md` §K.
- Declare the layer per texture; `Block#getBlockLayer()` returns the `EnumWorldBlockLayer`. — `actually additions\PORTING\RENDERING.md` §Lighting/GL state.
- Thermal R5b: `canRenderInLayer` = SOLID+CUTOUT+TRANSLUCENT for the fluid-machine face.
## Technical Explanation
The layer chooses blending/alpha-test/culling in the chunk pipeline; a cutout texture on SOLID is rendered without the cutout test, so transparent texels become opaque.
## Applicability
- Universal: Any block with non-opaque textures on 1.8.9.
- Minecraft-version-specific: 1.8.9 (no per-layer alpha in baked JSON).
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: No.
## Verification
Extra Utilities: multiple fixes user-verified. Thermal classic: engine atlas split / opaque core PNGs (documented). OpenBlocks: tank item crash fixed.
## Evidence
`extrautilities-1.8.9\RENDERING.md` per-module `Layer:` lines; `staging\_audit\extrautilities.md` §K/M; `archive\thermal series\RENDERING.md` §R5b.
## Limitations
None documented.

---

# RENDER-016 — `isGlobalRenderer()` absent in 1.8.9 → global rendering via `RenderWorldLastEvent`
## Origin
- Original mod: Actually Additions (laser relay)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `staging\_audit\actually-additions.md`; `actually additions\PORTING\PORTING_LOG.md`
- Relevant section: AA §K (General MC 1.8.9); `## SLICE 2b`
## Problem
A TESR-based beam/laser is frustum-culled and/or draws a frame late.
## Root Cause
"`isGlobalRenderer()` does not exist in 1.8.9 → a TESR is frustum-culled; global rendering must use `RenderWorldLastEvent`." — `staging\_audit\actually-additions.md` §K (cit. `PORTING_LOG.md` `## SLICE 2b` item 2).
## Incorrect Approaches
- "First-attempt laser rendering approach (per-endpoint TESR) failed and had to be redone: `## SLICE 2` (TESR registered) vs `## SLICE 2b` item 2 ('removed the TESR (`RenderLaserRelay` deleted, registration removed)')." — `staging\_audit\actually-additions.md` §M.
## Correct Solution
- Replace the TESR with a `RenderWorldLastEvent` handler. — `staging\_audit\actually-additions.md` §G (`## SLICE 2b`).
## Technical Explanation
A 1.8.9 TESR is bound to a block/TE position and is frustum-culled with the chunk; a world-wide or long-span beam needs the global last-render hook.
## Applicability
- Universal: World-spanning beams/lines on 1.8.9.
- Minecraft-version-specific: 1.8.9 (API absent).
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: AA laser relay is the instance.
## Verification
AA: laser disappearing fixed by the replacement; client visual check was "pending"/"not yet verified in-game" at audit time per AA §O.
## Evidence
`staging\_audit\actually-additions.md` §G/§K/§M/O.
## Limitations
AA explicitly flags client behaviour as UNVERIFIED-CLIENT at the audited state.

---

# RENDER-017 — 1.8.9 model-pipeline landmines (`parent`+`elements`, `builtin/generated`, `block/cube`)
## Origin
- Original mod: multiple (IC2 Classic, Actually Additions, Extra Utilities, OpenBlocks, BuildCraft, Refined Storage)
- Source document: `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`; `actually additions\PORTING\RENDERING.md`; `ic2 classic\RENDERING_NOTES.md`; `staging\_audit\buildcraft.md`; `staging\_audit\refined-storage.md`
- Relevant section: `## 1.8.9 model-pipeline landmines (absolute)`; `## Rules that apply to every AA ported block/item`; `## M04` items 6/9; BC §K.1; RS §K #2/#5
## Problem
JSON models fail to load ("found both"), front-end models missingno, blocks invisible.
## Root Cause
`ModelBlock.Deserializer` throws on `"parent"` + `"elements"` together (`found both`); `item/generated` / `block/block` / bare `cube` do not exist in 1.8.9. — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`; `actually additions\PORTING\RENDERING.md`.
## Incorrect Approaches
- 1.9+ `item/generated` parent (missing in 1.8.9) — recurring across mods (IC2, AA, thermal, OpenBlocks, Refined Storage).
- `"parent"` + `"elements"` in one file (IC2 batch 9; thermal B-FRAME; BuildCraft slices 7/12).
- `"elements": []` empty array (BuildCraft).
- `block/block` parent (does not exist — OpenBlocks anvil/shower; IC2).
- Scalar `"scale"` (must be a JsonArray).
- A 3D ItemBlock model with no `display` → identity transform (full-size in hand).
## Correct Solution
- Flats use `builtin/generated`; cubes use `block/cube`; never combine `parent`+`elements`; no `multipart` in 1.8.9 → expand into `variants`; sub-cube item models are elements-only with **no** parent (vanilla `pressure_plate_up` precedent); transforms fall back to `ItemCameraTransforms.DEFAULT`. — `ic2 classic\RENDERING_NOTES.md` #6/#9; `actually additions\PORTING\RENDERING.md`.
- "Never combine `"parent"` and `"elements"` (ModelBlock.Deserializer "found both")." — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §landmines.
- A model with no `display` gets the identity transform; add explicit `display` from the vanilla `block/block`/item models. — `staging\_audit\buildcraft.md` §K.1/§N.
## Technical Explanation
The deserializer enforces either-elements-or-parent; missing, upgraded parent names cause a FileNotFoundException inside `resolveDependencies` (logged only by variant) — see RENDER-018.
## Applicability
- Universal: All 1.8.9 JSON model authoring.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: No.
## Verification
Verified across several mods (repeated fix rounds); "0/1595 vanilla models combine them" (IC2 batch 9).
## Evidence
`porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §landmines; `actually additions\PORTING\RENDERING.md`; `ic2 classic\RENDERING_NOTES.md` #6/#9; `staging\_audit\buildcraft.md` §K.1/§M; `staging\_audit\refined-storage.md` §K.
## Limitations
None documented.

---

# RENDER-018 — Flat item / block-item `display` transforms are required and version-specific
## Origin
- Original mod: OpenBlocks; Refined Storage; Extra Utilities; IC2 Classic; thermal
- Source document: `openblocks\...\ARCHITECTURE.md`; `staging\_audit\refined-storage.md`; `extrautilities-1.8.9\RENDERING.md`; `ic2 classic\RENDERING_NOTES.md`
- Relevant section: OpenBlocks "Item models ROOT CAUSE (fix loop 4)"; RS §K #1; `## Chandelier (M6)`; IC2 #11; IC2 `## Post-deploy regression fix`
## Problem
Flat items render flat/oversized/wrong scale in hand; 3D block items render at full scale in hand.
## Root Cause
1.8.9 `builtin/generated` does **not** carry the implicit hand transforms that 1.9's `item/generated` carries; the parent load inside `resolveDependencies` threw a FileNotFoundException (logged only by variant). — OpenBlocks "Item models ROOT CAUSE (fix loop 4)".
For 3D ItemBlock cubes with `parent: block/cube`/raw `elements` and no `display`, the engine uses `ItemCameraTransforms.DEFAULT` (identity) → full scale in hand. — `ic2 classic\RENDERING_MIGRATION.md` §Post-deploy regression fix.
## Incorrect Approaches
- Copying 1.12.2 `item/generated` parent (does not exist) — OpenBlocks fix loops 1–4 chased the wrong file for four probe cycles.
- Copying 1.12.2 `thirdperson_righthand` numbers literally (OpenBlocks: "generated-TPP values user-REJECTED (tiny/flat/floating — 1.12.2 Forge wraps display transforms in `blockCenterToCorner`, a frame shift 1.8.9 lacks)"). — `openblocks\...\ARCHITECTURE.md`.
- Declaring the vanilla `block.json` values in GUI/first-person/ground contexts stacks and shrinks the item (Extra Utilities Drum M15 fix round 11).
## Correct Solution
- Flat items: `parent: builtin/generated` + explicit vanilla 1.8.9 `display` (thirdperson rot [-90,0,0]/trans [0,1,-3]/scale 0.55; firstperson [0,-135,25]/[0,4,2]/1.7 — from `iron_ingot`/redstone-family, or dandelion for cross items). — `staging\_audit\refined-storage.md` §K #1; `extrautilities-1.8.9\RENDERING.md` `## Chandelier (M6)`.
- 3D block items: declare only the vanilla block-item `thirdperson` transform (rot [10,-45,170], trans [0,1.5,-2.75], scale .375); leave GUI/first-person/ground to engine defaults. — `ic2 classic\RENDERING_MIGRATION.md` §Post-deploy regression fix; thermal archive.
- `ForgeHooksClient.handleCameraTransforms` applies the perspective map **instead of** JSON `display` for `IPerspectiveAwareModel`. — `staging\_audit\extrautilities.md` §K.
- `LayerHeldItem` applies an extra 0.375 scale to `renderType==2` ItemBlocks; do not double-apply. — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §landmines.
## Technical Explanation
1.8.9 has no implicit display inheritance at the `builtin/generated` parent, so transforms must be authored per model; the frame conventions differ from 1.12.2 so numbers cannot be transplanted literally.
## Applicability
- Universal: All flat and block item models on 1.8.9.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: The chosen numbers are vanilla-parity; per-item tuning is mod-specific.
## Verification
OpenBlocks user-verified FPP/TPP; Refined Storage documented repeatedly; IC2 user test pending at that doc's time; Extra Utilities user-verified.
## Evidence
`openblocks\...\ARCHITECTURE.md` item models; `staging\_audit\refined-storage.md` §K #1; `extrautilities-1.8.9\RENDERING.md` `## Chandelier (M6)`; `ic2 classic\RENDERING_MIGRATION.md` §Post-deploy regression fix.
## Limitations
"1.8.9-default TPP still mismatches" was left open in OpenBlocks REFINEMENT 2; later REFINEMENT 3 adopted the vanilla flat-item values.

---

# RENDER-019 — Texture stitching: lazily-baked model textures must be registered at `TextureStitchEvent.Pre`; never register the same file twice
## Origin
- Original mod: OpenBlocks (Vacuum Hopper nozzle); Thermal classic (energy cell core)
- Source document: `openblocks\...\ARCHITECTURE.md`; `staging\_audit\thermal-expansion.md`
- Relevant section: Vacuum Hopper "Nozzle texture stitch (fix loop 1)"; thermal `CF2-9`, §K
## Problem
A lazily-baked model's textures render purple-black; or a sprite is orphaned and samples atlas (0,0).
## Root Cause
"models baked LAZILY at runtime via `ModelLoaderRegistry` (smart-model pieces) never pass through the blockstate bake, so their textures are never stitched into the atlas". — `openblocks\...\ARCHITECTURE.md` Vacuum Hopper.
Separately, `TextureMap.registerSprite` caches by location **string** but looks up by location **object**: registering the same file twice orphans the first sprite (zero-area UVs, samples atlas (0,0)). — `staging\_audit\thermal-expansion.md` §K (`CF2-9`).
## Incorrect Approaches
- Assuming a smart-model piece's texture auto-stitches because the body renders (tank edges "never hit this because they reuse the already-stitched tank sprite"). — OpenBlocks.
- Registering the same texture file twice (thermal `CF2-9`, recurrence guarded in its `RENDERING.md` §Known deviations).
## Correct Solution
- "STANDING LESSON: any lazily-baked model texture must be registered explicitly at `TextureStitchEvent.Pre`." — OpenBlocks Vacuum Hopper.
- "Never register the same texture file twice" — share one sprite object between keys that resolve to the same file. — `staging\_audit\thermal-expansion.md` §K/§N.
## Technical Explanation
The blockstate bake triggers texture collection; a model loaded outside that path bypasses collection. Duplicate registration replaces the map entry while the first `TextureAtlasSprite` object remains referenced with invalid UVs.
## Applicability
- Universal: Any programmatically/lazily-baked 1.8.9 model.
- Minecraft-version-specific: 1.8.9 one-atlas stitching.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: No.
## Verification
OpenBlocks: fixed (nozzles correct). Thermal: documented recurrence.
## Evidence
`openblocks\...\ARCHITECTURE.md` Vacuum Hopper fix loop 1; `staging\_audit\thermal-expansion.md` §K/§M.
## Limitations
None documented.

---

# RENDER-020 — Baked cable migration attempted and rejected in-game (keep TESR)
## Origin
- Original mod: IC2 Classic (1.7.10→1.8.9)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md`; `staging\_audit\ic2-classic.md`
- Relevant section: `## Phase I — FINAL verdict: C (KEEP TESR, user decision 2026-09-15)`
## Problem
Converting a neighbour-dependent cable from TESR to a baked `ISmartBlockModel`.
## Root Cause
"Root cause not established in the documentation." (The prototype "broke things in-game" but the document does not name the mechanism.)
## Incorrect Approaches
- The flag-gated prototype (`e317d7d`): `CableExtendedState` + `CableBakedModel` transcribing the TESR's 7-case box tree into ITEM-format quads; "The prototype broke things in-game. Per user decision: NO baked migration, TESR stays, no changes. Reverted via `c5bc977` (pure revert of `e317d7d`); rebuilt jar is byte-identical to the approved batch-13 jar." — `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase I.
## Correct Solution
- Keep the TESR for cables. Later (2026-11-30) a fresh migration reused the 1.10.2 backport's working `ISmartBlockModel` mechanism and was accepted ("Cables were previously rejected as baked (`c5bc977`); this pass uses the backport's working `ISmartBlockModel` mechanism and is validated last."). — `ic2 classic\RENDERING_MIGRATION.md` §Slices/§Risks.
## Technical Explanation
No mechanism is documented for the first failure; the record is preserved so the experiment is not repeated without new evidence.
## Applicability
- Universal: Neighbour-dependent dynamic geometry migration.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9 (also studied 1855).
- Mod-specific: IC2 cables specifically.
## Verification
First attempt: rejected in-game by user, reverted; rebuilt jar byte-identical to approved jar. Second attempt (2026-11-30): deployed `A0DC495D` then fixed `C4EA90EE`; user test.
## Evidence
`ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase I; `ic2 classic\RENDERING_MIGRATION.md` §Slices/§Risks.
## Limitations
The first failure's root cause is not documented — treat as an open question, not as a proof that baked cables cannot work.

---

# RENDER-021 — TESR renders a frame late during chunk-mesh rebuild (F3+A flicker)
## Origin
- Original mod: Thermal Expansion (1.7.10→1.8.9 archive)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `archive\thermal series\RENDERING.md`
- Relevant section: `### R5. Machine`
## Problem
A TESR overlay (side-config trim) flickers during chunk-mesh rebuilds (F3+A).
## Root Cause
"TESR renders a frame late during chunk-mesh rebuilds — unfixable in a TESR". — `archive\thermal series\RENDERING.md` §R5.
## Incorrect Approaches
- The `RenderMachineOverlay` TESR (trim quads) tolerated the flicker until "persistent F3+A flicker ... plus the dark/bright lighting reports forced the structural fix". — same heading.
## Correct Solution
- Move the overlay into the chunk pipeline: "TESR DELETED, replaced by `render/BakedMachineModel` (ISmartBlockModel over ExtendedBlockState sideCache, FaceBakery trim quads in chunk mesh — the true 1.7.10 pass-1 equivalent, world light/AO automatic)." — same heading.
## Technical Explanation
A TESR draws after the chunk mesh; during a rebuild the two are momentarily out of sync. Baked quads ride the standard chunk pipeline, so brightness/AO match the base faces by construction.
## Applicability
- Universal: TESR overlays that should track chunk geometry exactly.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: Thermal machine trim is the instance.
## Verification
Thermal pulverizer: user-verified round by round (documentation-asserted).
## Evidence
`archive\thermal series\RENDERING.md` §R5.
## Limitations
None documented.

---

# RENDER-022 — Multi-frame (animated) textures need `.png.mcmeta`; atlas rejects non-square/non-animated
## Origin
- Original mod: Thermal classic
- Source document: `staging\_audit\thermal-expansion.md`; `staging\_audit\buildcraft.md`
- Relevant section: thermal §K; buildcraft §K.1
## Problem
Animated texture strips are rejected by the stitcher, or a non-square sheet is rejected.
## Root Cause
"Multi-frame texture (height ≠ width) must ship `.png.mcmeta` (`{"animation":{}}`) or the stitcher rejects it (`broken aspect ratio and not an animation`)." — `staging\_audit\thermal-expansion.md` §K. Same for BuildCraft 64x32 sheets (rescaled to 64x64). — `staging\_audit\buildcraft.md` §K.1.
## Incorrect Approaches
- 64x32 model sheets fed to the block atlas (BuildCraft engines/hopper).
- Missing `.png.mcmeta` on an animated strip (thermal recurring: `S2-F1-3`, `S3-F1-1`, `S6-F2-2`).
## Correct Solution
- Ship `.png.mcmeta` (`{"animation":{}}`) for height≠width animated textures; for non-square static sheets, split into a square atlas copy + a particle crop, or nearest-neighbour row duplicate to 64x64 so existing UVs stay valid. — `staging\_audit\thermal-expansion.md` §K/§N; `staging\_audit\buildcraft.md` §N.
## Technical Explanation
The 1.8.9 stitcher requires square power-of-two sprites unless declared animated.
## Applicability
- Universal: 1.8.9 texture atlas authoring.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: No.
## Verification
Thermal/BuildCraft: fixes user-verified per their logs.
## Evidence
`staging\_audit\thermal-expansion.md` §K/M/N; `staging\_audit\buildcraft.md` §K.1/§N.
## Limitations
None documented.

---

## Open Questions
- The internal state-coalescing behaviour of 1.8.9 `GlStateManager` is not documented in the audited sources; BuildCraft records only `GlStateManager` ↔ raw `GL11` equivalence as an **assumption** (`ASSUMPTIONS.md` A30). Is GlStateManager state-caching actually observable in a TESR? (Open — do not assume.)
- IC2's baked-vs-TESR brightness parity (FaceBakery diffuse vs per-face neighbour light) is flagged as unverified in `RENDERING_MIGRATION.md` §Risks. (Open.)
- The first IC2 baked-cable prototype failure's mechanism is not documented (`M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase I). (Open.)
- Does `getExtendedState` allocation cost measurably matter during chunk rebuild at scale? (`RENDERING_MIGRATION.md` §Risks says keep it light; no measurements.) (Open.)
- Thermal `R4` (Light halo) and `R9` (Tank fluid: TESR vs baked-fluid) approach decisions are explicitly unresolved (`archive\thermal series\RENDERING.md` §R4/§R9). (Open.)
- AA's laser `RenderWorldLastEvent` replacement and most AA client visuals are UNVERIFIED-CLIENT at the audited state (`staging\_audit\actually-additions.md` §O). (Open.)
- Extra Utilities M12/M13 render verification status is contradictory across docs (`staging\_audit\extrautilities.md` §P1). (Open.)
