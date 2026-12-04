# MODEL — JSON models, blockstates, texture stitching, asset & lang rules (1.8.9 Mod Porting)

Extraction of reusable knowledge for the universal Minecraft 1.8.9 mod-porting framework.
Every record is a problem that at least one audited port hit. All source documents and code
are READ-ONLY; this file only records them. Citations are `<path>` + `<heading/§id>`.
Where the documentation does not establish a cause, the field states so verbatim.

Prefix: `MODEL-`.

---

# MODEL-001 — A JSON model may not declare both `parent` and `elements`

## Origin
- Original mod: BuildCraft (1.5.2→1.8.9); IC2 Classic (1.7.10→1.8.9); Thermal Expansion (1.5.2/1.11.2→1.8.9); IC2C port (1.10.2→1.8.9)
- Original Minecraft version: mixed (1.5.2, 1.7.10, 1.10.2, 1.11.2)
- Target Minecraft version: 1.8.9
- Source document: `buildcraft.md` §K.1 / §M; `ic2-classic.md` §G.1 / §K.3 / §M; `thermal-expansion.md` §G (Copy B) / §K (General Forge); `_HARVEST_knowledge.md` §K (ic2 line 1166, thermal line 2317)
- Relevant section: BuildCraft `API_DELTA.md` "slice 7 note 10"; Thermal `PORTING_LOG.md` §"2026-09-08 — Session 3" (B-FRAME); IC2 `RENDERING_NOTES.md` #9; IC2 `...\PORTING\RENDERING.md` §landmines

## Problem
Forge 1.8.9 refuses to load a model JSON that contains both a `"parent"` and a top-level
`"elements"` array. The block/item renders as missing (missingno) until the JSON is split.

## Root Cause
1.8.9's `ModelBlock.Deserializer` enforces that a model has *either* `elements` *or* `parent`;
supplying both throws `JsonParseException: BlockModel requires either elements or parent, found both`.
This is an engine-level parser rule, confirmed independently by multiple ports.

## Incorrect Approaches
- Copying a 1.5.2/1.7.10/1.9-era model verbatim that combined a parent texture set with local
  `elements` (documented as recurring across BuildCraft slices 7, 9f, 10, 11, 12).
- Adding `"elements": []` as a placeholder — an empty elements list is also invalid
  (LP/tinkers delta §8; BuildCraft §M).

## Correct Solution
Give each model file a single role:
- geometry models: `elements` only (no `parent`);
- variant/texture children: `parent` only (no `elements`).
Split a combined model into a base geometry model plus children that only reference `parent`.
IC2's rule: "sub-cube item models are elements-only, no parent."

## Technical Explanation
The 1.8.9 model loader treats `parent` and `elements` as mutually exclusive model definitions.
A child provides inheritance/overrides; geometry lives in exactly one model in the chain.
Baking resolves the parent chain first, then applies overrides.

## Applicability
- Universal: yes — engine rule for any 1.8.9 asset pack.
- Minecraft-version-specific: yes — 1.8.9 rejects the combination; later versions changed
  deserializer behaviour/leniency.
- Forge-version-specific: the throw message quotes Forge's `ModelBlock.Deserializer`
  (Forge 11.15.1.2318); the rule is in the 1.8.9 model loader.
- Mod-specific: no — this is generic asset syntax.

## Verification
VERIFIED — the failure is a deterministic parser rejection documented as observed and fixed in
independent ports (BuildCraft, Thermal Expansion, IC2 Classic/IC2C). No compile success is used
as evidence.

## Evidence
- `buildcraft.md` §K.1: "A model may not declare both `parent` and `elements`
  (`BlockModel requires either elements or parent, found both`)" — `API_DELTA.md` slice 7 note 10; `STATE.md` "Handoff Snapshot".
- `thermal-expansion.md` §G Copy B: "B-FRAME: any model with both `parent` and `elements` throws
  `JsonParseException("...found both")` in Forge 1.8.9 `ModelBlock.Deserializer`" — `PORTING_LOG.md` §"2026-09-08 — Session 3".
- `ic2-classic.md` §G.1 (batch-9b): "1.8.9's deserializer rejects with 'found both'".
- `_HARVEST_knowledge.md` §K (ic2 line 1166, thermal line 2317).

## Limitations
The docs do not quote the exact stack trace for every occurrence. The precise deserializer class
name differs between the Forge `ModelBlock.Deserializer` (BuildCraft/Thermal) and IC2's phrasing;
both describe the same rejection.

---

# MODEL-002 — Flat item models must parent `builtin/generated` (`item/generated` does not exist)

## Origin
- Original mod: Actually Additions (1.11.2→1.8.9 proxy); Applied Energistics 1 (1.5.2→1.8.9); OpenBlocks (1.12.2→1.8.9); Refined Storage (1.11.2→1.8.9); Thermal Expansion (1.5.2→1.8.9); IC2 Classic; DartCraft; Baubles
- Original Minecraft version: mixed (1.5.2, 1.7.10, 1.11.2, 1.12.2)
- Target Minecraft version: 1.8.9
- Source document: `actually-additions.md` §K; `ae1-189.md` §G/§K/§M; `openblocks.md` §F/§K/§M; `refined-storage.md` §K; `thermal-expansion.md` §G/§K (Copy A/B); `baubles-friendlychests.md` §K
- Relevant section: AA `RENDERING.md` → `## Rules that apply to every AA ported block/item (1.8.9)`; AE1 `RENDERING.md` "Client fix 1" + `STATE.md` HANDOFF "Trap to remember"; OpenBlocks `PORTING_LOG.md` §"2026-09-12 — Feature: Hang Glider (ROOT CAUSE FOUND…)"; Thermal `STATE.md` §Reference notes / `PORTING_LOG.md` `S6-F1-1`; Baubles `RENDERING.md` §"Item model"

## Problem
A flat item model copied from a later version declares `"parent": "item/generated"`. In 1.8.9
no `models/item/generated.json` exists, so the model fails to resolve and the item renders as
missingno / huge in hand.

## Root Cause
1.8.9 vanilla ships 515 item JSONs but **no** `generated` / `handheld` parent files. The
later-version parents (`item/generated`, `item/handheld`) do not exist in the 1.8.9 client jar.
The documented, recurring mistake is carrying the 1.9+/1.12.2 parent name into a 1.8.9 port.

## Incorrect Approaches
- `"parent": "item/generated"` (OpenBlocks glider/AA hoe; thermal; AE1).
- `"parent": "item/handheld"` (Actually Additions item, per OpenBlocks §M).
- Concluding the registry contents were wrong when only the parent was wrong — OpenBlocks first
  dumped the registry by reflection before finding the parent name (fix loop 3).

## Correct Solution
Use `"parent": "builtin/generated"` for flat items. Because `builtin/generated` does **not** carry
implicit hand transforms on 1.8.9, also add an explicit `display` block (see MODEL-018).

## Technical Explanation
`builtin/generated` is the 1.8.9 built-in "flat billboard" parent (equivalent to the 1.7.10
flat-item path). Item model *files* are resolved from the registered variant-name string by
`ModelBakery`; `item/generated` maps to a non-existent file and falls back to the missing model.

## Applicability
- Universal: yes for any 1.8.9 mod porting flat items from 1.9+.
- Minecraft-version-specific: the exact parent name is version-bound — `builtin/generated` on
  1.8.9 vs `item/generated` on 1.9+.
- Forge-version-specific: no (vanilla resource).
- Mod-specific: no.

## Verification
VERIFIED — OpenBlocks records user confirmation "TPP identical to 1.12.2 on 2026-09-12"; AE1
records "Client fix 1"; Thermal `S6-F1-1`. The 515-JSON observation is a direct file listing.
(In-repo screenshots/logs were not re-checked by the audit.)

## Evidence
- `openblocks.md` §K: "`models/item/generated.json` does not exist in 1.8.9 vanilla; 1.8.9 items
  use `"parent": "builtin/generated"`; 515 item JSONs in the client jar, no generated/handheld files."
- `ae1-189.md` §K: "1.8.9 has **no** `models/item/generated.json`. Flat item models must parent
  `builtin/generated` … `item/generated` resolves to the missing model (missingno, huge in hand)."
- `baubles-friendlychests.md` §K: "`item/generated` model parent does not exist; use `builtin/generated`."
- `actually-additions.md` §K (line 38) and §M.

## Limitations
The docs do not enumerate every item JSON corrected; some ports applied the fix to "all 54/64"
models at once (Refined Storage, IC2), which is a batch claim.

---

# MODEL-003 — `block/block` parent does not exist; use `block/cube`

## Origin
- Original mod: OpenBlocks (1.12.2→1.8.9); IC2 Classic (1.7.10→1.8.9); Actually Additions (1.11.2→1.8.9 proxy)
- Original Minecraft version: 1.7.10, 1.11.2, 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `openblocks.md` §K/§M; `ic2-classic.md` §K.3/§N; `actually-additions.md` §K
- Relevant section: OpenBlocks `ARCHITECTURE.md` → `### Auto Anvil`; IC2 `RENDERING_NOTES.md` #6; AA `RENDERING.md` → `## Rules that apply to every AA ported block/item (1.8.9)`

## Problem
Block models that parent `block/block` (a common 1.9+/1.12 parent) do not resolve on 1.8.9.

## Root Cause
`models/block/block.json` does not exist in the 1.8.9 vanilla jar. The 1.8.9 equivalent base cube
model is `block/cube`. (Bare `cube` is also not a valid 1.8.9 parent name — IC2.)

## Incorrect Approaches
- `"parent": "block/block"` (OpenBlocks Auto Anvil; BuildCraft model fix list; Thermal Copy A trim
  art referencing `block/block`).
- Bare `"parent": "cube"` (IC2 modern-parent mistake).

## Correct Solution
Use `"parent": "block/cube"` for a standard cube. When adding explicit `display` transforms, copy
them from the vanilla `block/cube` model (BuildCraft reuses "verbatim vanilla block-item `display`").

## Technical Explanation
1.8.9's built-in block parents are `block/cube`, `block/cube_all`, `block/orientable`, etc.
`block/block` is a later addition. A missing parent resolves to the missing model.

## Applicability
- Universal: yes for 1.8.9 assets.
- Minecraft-version-specific: yes (parent naming changed across versions).
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — documented across three independent ports as observed failures and fixes; IC2
`RENDERING_NOTES.md` #6 explicitly lists `block/block` among names that "do not exist".

## Evidence
- `openblocks.md` §K: "`block/block` parent does not exist in 1.8.9 (`ARCHITECTURE.md` → `### Auto Anvil`)."
- `ic2-classic.md` §K.3: "cubes use `block/cube` … `item/generated`/bare `cube`/`block/block` do not exist (`RENDERING_NOTES.md` #6/#9)."
- `actually-additions.md` §K (line 38): "`block/block` does not exist → use `block/cube`."

## Limitations
None material.

---

# MODEL-004 — Sub-cube item models are elements-only (no parent)

## Origin
- Original mod: IC2 Classic (1.7.10→1.8.9); IC2C port (1.10.2→1.8.9)
- Original Minecraft version: 1.7.10 / 1.10.2
- Target Minecraft version: 1.8.9
- Source document: `ic2-classic.md` §G.1 / §K.3 / §N
- Relevant section: `ic2 classic\RENDERING_NOTES.md` #9; `...\PORTING\RENDERING.md` §landmines

## Problem
3D sub-cube item models that also reference a parent fail (see MODEL-001). The port needed a
reliable pattern for 3D item cubes.

## Root Cause
Sub-cube item geometry plus a parent is the banned combination (MODEL-001). 1.8.9 item models
that draw a full cube from JSON must either be elements-only or use a single legal parent.

## Incorrect Approaches
None documented beyond the general parent+elements mistake.

## Correct Solution
Build 3D item models as elements-only (no `parent`). Add an explicit `display` block
(see MODEL-018), since a 3D ItemBlock cube otherwise gets identity transforms and renders
full-size in hand (IC2 `RENDERING_MIGRATION.md` §Post-deploy fix).

## Technical Explanation
Elements-only models are self-contained geometry; the item bake then applies the `display`
perspective map. This is IC2's documented convention ("Elements-only sub-cube item models, no parent").

## Applicability
- Universal: pattern applies to any 1.8.9 mod with custom 3D item geometry.
- Minecraft-version-specific: yes.
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — IC2 lists it as a repeated solution; corroborated by the parent+elements ban.

## Evidence
- `ic2-classic.md` §N: "**Elements-only sub-cube item models, no parent** (`ic2 classic\RENDERING_NOTES.md` #9)."
- `ic2-classic.md` §K.3: "JSON model may NOT combine `parent` + `elements` …; sub-cube item models are elements-only."

## Limitations
Not tied to a single logged fix; it is a standing convention.

---

# MODEL-005 — Blockstate `"model"` refs are relative to `models/block/` (double `block/` bug)

## Origin
- Original mod: Applied Energistics 1 (1.5.2→1.8.9); BuildCraft (1.5.2→1.8.9); Actually Additions (1.11.2→1.8.9 proxy)
- Original Minecraft version: 1.5.2, 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `ae1-189.md` §G/§K/§M; `buildcraft.md` §F.2; `actually-additions.md` §K
- Relevant section: AE1 `API_DELTA.md` §9 + `STATE.md` Slice 3a fix 2(a)/(b) + `RENDERING.md` "Model rules"/"Implemented in slice 3a"; BuildCraft `STATE.md` "Handoff Snapshot"/`evidence/slice12_*`; AA `RENDERING.md` → `## Rules that apply to every AA ported block/item (1.8.9)`

## Problem
A blockstate `"model"` value written as `modid:block/foo` (including the `block/` segment) doubles
the prefix and produces a missing model. The correct relative form is `modid:foo`.

## Root Cause
`ForgeBlockStateV1.Variant.Deserializer#getBlockLocation` automatically prepends `block/` to a
blockstate `"model"` value, which is therefore interpreted relative to `models/block/`. Writing the
`block/` segment explicitly yields `models/block/block/foo.json`.

## Incorrect Approaches
- `"model": "appliedenergistics:block/controller"` (AE1 Slice 3a fix 2(a)/(b)).
- Factory blockstate double `block/` (BuildCraft slice 12).

## Correct Solution
Write the model path relative to `models/block/`: `"model": "modid:controller"`. By contrast, a
model's `"parent"` is a full path (`"parent": "block/cube"`), and item models resolve via
`ModelBakery` to `models/item/<name>.json`.

## Technical Explanation
Forge's blockstate parser reserves the directory and prepends it. Item model resolution is
separate (item paths are relative to `models/item/`). Confusing the two conventions produces the
doubled-segment bug.

## Applicability
- Universal: yes — Forge 1.8.9 blockstate convention.
- Minecraft-version-specific: 1.8.9/1.8.x; the prefixing behaviour is Forge's.
- Forge-version-specific: yes — `ForgeBlockStateV1.Variant.Deserializer#getBlockLocation` (Forge 11.15.1.2318).
- Mod-specific: no.

## Verification
VERIFIED — AE1 records the observed doubled-prefix bug and fix; BuildCraft records the same in the
slice-12 passes. The mechanism is named down to the Forge method.

## Evidence
- `ae1-189.md` §K: "Blockstate model refs are relative to `models/block/`: use `appliedenergistics:controller`, not `...:block/controller`."
- `_HARVEST_knowledge.md` line 37: "Blockstate `"model"` values are prefixed with `block/` by `ForgeBlockStateV1.Variant.Deserializer#getBlockLocation`".
- `buildcraft.md` §F.2: "Factory blockstate double `block/`".

## Limitations
None material. Note the separate `refined-storage` observation that a custom `accepts()`
comparing against an unprefixed path never matched because Forge prepends `block/`
(see MODEL-024).

---

# MODEL-006 — Enumerate every variant combination in the blockstate file

## Origin
- Original mod: OpenBlocks (1.12.2→1.8.9)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `openblocks.md` §G
- Relevant section: `PORTING_LOG.md` → `## 2026-09-12 — Feature: XP Drain + XP Shower (fix loop 1 …)`

## Problem
A blockstate that does not list every active state-property combination leaves some states without
a model → a missing-texture cube for those states (e.g. shower missing-texture cube).

## Root Cause
1.8.9 selects the model by (blockstate location + property values). If the blockstate JSON omits a
combination, no model is baked for it.

## Incorrect Approaches
None documented beyond the initial incomplete file.

## Correct Solution
"Blockstate must enumerate facing × powered (8)" for the XP Shower. Enumerate the full cross-product
of active properties (or add a `default`/catch-all variant where supported by the format).

## Technical Explanation
The blockstate is the map from state → `ModelResourceLocation`; a state with no entry resolves to
the missing model. Forge's blockstate format supports variant lists and a default variant; the
port fixed the omission by listing all eight combinations.

## Applicability
- Universal: yes — blockstate ↔ model mapping is core 1.8.9 behaviour.
- Minecraft-version-specific: 1.8.9/1.8.x.
- Forge-version-specific: the JSON variant syntax is Forge's.
- Mod-specific: no.

## Verification
VERIFIED — OpenBlocks records the fix (fix loop 1) and the port user-confirmed the feature.

## Evidence
- `openblocks.md` §G: "Shower missing-texture cube | Blockstate must enumerate facing × powered (8) | `## 2026-09-12 — Feature: XP Drain + XP Shower (fix loop 1 …)`".

## Limitations
The audit does not re-check the final JSON; the claim is from the port log.

---

# MODEL-007 — The model bake is keyed by blockstate location, not model location

## Origin
- Original mod: IC2 Classic (1.7.10→1.8.9); IC2C port (1.10.2→1.8.9)
- Original Minecraft version: 1.7.10 / 1.10.2
- Target Minecraft version: 1.8.9
- Source document: `ic2-classic.md` §G.1 / §K.3 / §M
- Relevant section: `...\PORTING\RENDERING.md` §Model location/bake-key rule; `ic2 classic\PORTING_LOG.md` M10 polish 2b; `RENDERING_MIGRATION.md` §Post-deploy regression fix

## Problem
A custom bake installer keyed on the **model** name failed / installed nothing. The installer had
to be keyed on the **blockstate** location instead.

## Root Cause
Forge 1.8.9's `ModelBakeEvent` exposes a model registry keyed by `ModelResourceLocation` where the
block's location carries the state; the bake key is the blockstate location, not the model file
location. A wrong registry name (e.g. `"cable"` vs `"cableBlock"`) meant `getModel()` returned
nothing (wrong bake key, `M10 polish 2b`), and the corrected installer had to use the blockstate
key.

## Incorrect Approaches
- Keying the bake installer on a model name rather than the blockstate location/MRL.
- Using the wrong registry name string (`"cable"` vs `"cableBlock"`) in the installer
  (`RENDERING_MIGRATION.md` §Post-deploy regression fix).

## Correct Solution
Install/replace dynamic models against the correct `ModelResourceLocation` (blockstate-keyed).
For state-dependent geometry on 1.8.9, use Forge `ISmartBlockModel` + `getExtendedState`
(`ibakedmodel` has no state argument), as in the cable→baked migration.

## Technical Explanation
1.8.9's bake map is populated per blockstate MRL; `ISmartBlockModel`/`getExtendedState` is the
1.8.9 route to pass state into a dynamic model (the 1.9+ `IBakedModel#getQuads(state)` signature
does not exist). A wrong-key installer silently no-ops.

## Applicability
- Universal: pattern for any 1.8.9 dynamic/baked model work.
- Minecraft-version-specific: 1.8.9 (`ISmartBlockModel` is the 1.8.9/1.9 interface).
- Forge-version-specific: Forge 11.15.1.2318 model bake.
- Mod-specific: the `"cable"`→`"cableBlock"` example is IC2-specific.

## Verification
VERIFIED — IC2 records the wrong-key regression and fix; the interface fact is documented as
confirmed in Forge sources.

## Evidence
- `ic2-classic.md` §K.3: "Bake is keyed by **blockstate location**, not model location (`...\PORTING\RENDERING.md` §Model location/bake-key rule; `ic2 classic\PORTING_LOG.md` M10 polish 2b)."
- `ic2-classic.md` §M: "**Wrong registry name in a bake installer** (`"cable"` vs `"cableBlock"`)".

## Limitations
The docs do not give the exact API call for the corrected installer; the rule is stated at the
conceptual level.

---

# MODEL-008 — Non-standard registry names need a client `IStateMapper` to reach the clean asset domain

## Origin
- Original mod: BuildCraft (1.5.2→1.8.9); LP (BuildCraft-derived, planned); IC2 Classic (client state mapper)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `buildcraft.md` §K.2/§K.3/§N; `lp-tinkers-ae1.md` §N; `mekanism.md` §F/§G
- Relevant section: BuildCraft `API_DELTA.md` slice 7 note 1/note 14 + `evidence/slice12_frame_pipe_style_summary.txt` §1; LP delta §8/§3; Mekanism `PORTING_LOG.md` FIX-1

## Problem
Registry names that carry module prefixes (e.g. `buildcraft|energy:engineBlock`) do not map to the
clean asset domain (`buildcraft:...`), so models/textures are not found. A `facing` property was
also dropped when the state mapper did not forward it.

## Root Cause
The registry name determines the default `ModelResourceLocation`. When the registry name is not a
plain `modid:name`, the default asset path is wrong; a client `IStateMapper` must map the block
state to the intended asset resource location. Separately, a state mapper that does not reproduce
all properties leaves states pointing at the wrong model.

## Incorrect Approaches
- Relying on the default mapper for module-prefixed registry names.
- A state mapper that omitted a property (engine `facing`, then quarry/mining-well `facing`).

## Correct Solution
Register an `IStateMapper` (`ModelLoader.setCustomStateMapper`, exists on 1.8.9) that maps the block
to the clean `buildcraft` asset domain, preserving all orientation properties. LP's delta reuses
"metadata→properties + `IStateMapper`" as a repeated solution.

## Technical Explanation
`IStateMapper` converts `IBlockState` → `ModelResourceLocation`. It is the hook that decouples the
registry identity from the asset path and that can forward properties the default mapper ignores.
It is client-only (registered in client proxy/preInit — see MODEL-009 for the server-crash hazard).

## Applicability
- Universal: general Forge 1.8.9 technique.
- Minecraft-version-specific: 1.8.9/1.8.x (pre-`BlockStateContainer`).
- Forge-version-specific: `IStateMapper` + `ModelLoader.setCustomStateMapper` on Forge 2318.
- Mod-specific: the prefix scheme is BuildCraft's; Mekanism's `IStateMapper` crash is separate.

## Verification
VERIFIED — BuildCraft records the mapper for engines/tank/pump/refinery/laser/silicon/quarry and the
facing-forwarding regressions; Mekanism `IStateMapper` facts are corroborated by a crash report.

## Evidence
- `buildcraft.md` §K.3: "Module-prefixed registry names … vs clean asset domain (`buildcraft:...`) require a client `IStateMapper`." — `API_DELTA.md` slice 7 note 1/note 14.
- `buildcraft.md` §M: "**State mapper not forwarding a property** — engine, then quarry/mining well."
- `baubles-friendlychests.md` §K: "`ModelLoader.setCustomStateMapper` exists in 1.8.9 (`ARCHITECTURE.md` §3)."

## Limitations
The exact mapper implementation is not reproduced in the docs.

---

# MODEL-009 — `ModelResourceLocation` / `IStateMapper` are client-only and must not be touched server-side

## Origin
- Original mod: Mekanism (1.7.10→1.8.9); IC2C port (1.10.2→1.8.9)
- Original Minecraft version: 1.7.10 / 1.10.2
- Target Minecraft version: 1.8.9
- Source document: `mekanism.md` §F/§G/§K; `ic2-classic.md` §G.2/§K.1/§M
- Relevant section: Mekanism `API_DELTA.md` "Server path that force-loads mod classes" + `PORTING_LOG.md` FIX-1/FIX-2; IC2C `...\PORTING\API_DELTA.md` §2.31

## Problem
A dedicated server crashes with `NoClassDefFoundError: net/minecraft/client/renderer/block/statemap/IStateMapper`
or for `ModelResourceLocation` when a common class references these client-only classes.

## Root Cause
`IStateMapper` and `ModelResourceLocation` are `@SideOnly(CLIENT)`. FML `SideTransformer` strips
such classes/members on the dedicated server. `@ObjectHolder` classes are force-loaded by
`ObjectHolderRegistry.findObjectHolders` via `Class.forName(name, true, cl)` during
`Loader.preinitializeMods`, so any client-only member (field type, `<clinit>`, non-removed method)
in a common class throws. Removing a static field does not clean `<clinit>` → dangling `putstatic`
→ `NoSuchFieldError`.

## Incorrect Approaches
- Keeping `IStateMapper` registration in common `@ObjectHolder`/item classes (Mekanism P0-1).
- Keeping `ModelResourceLocation` fields in common item classes (Mekanism P0-2).
- Eagerly constructing a `ModelResourceLocation` (or `ModelResourceLocation[]`) server-side
  (IC2C §2.31; IC2 Classic eager `TextureAtlasSprite[]`).

## Correct Solution
Move client-only state-mapper/model code into `ClientProxy`/client-only methods, e.g. Mekanism
FIX-1 ("moved mapper registration to `ClientProxy`/`GeneratorsClientProxy.registerBlockRenders()`")
and FIX-2 ("moved `ModelResourceLocation` fields + `getWalkieTalkieModel(int)` into `ClientProxy`").

## Technical Explanation
The server never loads client render classes; referencing them from force-loaded common classes
fails class verification/linkage. Client render registration belongs in the client proxy, which
runs only on the physical client.

## Applicability
- Universal: critical for any 1.8.9 mod with server + client halves.
- Minecraft-version-specific: 1.8.9 `@SideOnly`/`SideTransformer` rules.
- Forge-version-specific: FML `ObjectHolderRegistry` force-loads `@ObjectHolder` classes on both sides.
- Mod-specific: the exact classes vary.

## Verification
VERIFIED — Mekanism's crash reports show the exact `NoClassDefFoundError`; the fix is recorded and
the class-load path is quoted from `API_DELTA.md`. IC2C corroborates.

## Evidence
- `mekanism.md` §F: crash reports show `NoClassDefFoundError: net/minecraft/client/renderer/block/statemap/IStateMapper`.
- `mekanism.md` §K: "FML `SideTransformer`: class annotated `@SideOnly(CLIENT)` loaded on SERVER throws `RuntimeException` … Removing a static field does not clean `<clinit>` → dangling `putstatic` → `NoSuchFieldError`."
- `ic2-classic.md` §K.1: "`ModelResourceLocation` is client-only; eagerly constructing it server-side throws `NoClassDefFoundError` via Forge `SideTransformer`."

## Limitations
The docs do not test every `@ObjectHolder` case; RISK-1 (PartSidedPipe/Gas/InfuseType) was still
"monitoring" at audit time.

---

# MODEL-010 — `missingno` from resource path / asset-domain / case mismatch

## Origin
- Original mod: Extra Utilities (1.12.2→1.8.9); Mekanism (1.7.10→1.8.9); Refined Storage (1.11.2→1.8.9); IC2 Classic
- Original Minecraft version: 1.7.10 / 1.11.2 / 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `extrautilities.md` §G; `mekanism.md` §F/§G/§K/§N; `refined-storage.md` §G; `ic2-classic.md` §G.2
- Relevant section: EU `PORTING_LOG.md` → `### Fix 2026-10-02 — missing model (magenta cube)`; Mekanism `PORTING_LOG.md` FIX-6 + `BUILD_AND_DEPLOY.md` "Asset linter (Phase 5 step 7)"; RS `PORTING_LOG.md` `## M01 fix — flat-item held transforms`; IC2 `RENDERING_NOTES.md` #5

## Problem
Blocks/items render as the magenta/black missing model ("missingno"). Causes documented: asset
folder domain not matching the lowercased mod id, texture filename case mismatches, and item JSONs
referencing stitched-only sprite names that are not real files.

## Root Cause
Resource lookup in jars/zips is **case-sensitive**. The mod id is lowercased (`GameData.addPrefix`)
and the asset domain must match (`assets/<lowercased modid>/`). Files named with different case
(`Teleporter.png` vs the referenced lowercase name) are not found. Item model JSONs pointing at a
stitched-only sprite (a `SubIcon`) rather than a real texture file orphan the sprite and render
orange/missing.

## Incorrect Approaches
- Shipping assets under a folder whose name differs only by case/domain
  (Extra Utilities `assets/extrautils/` ≠ modid `extrautilities`, EU M01; Mekanism CTM renames with
  two files missed).
- Referencing stitched-only sprite names in item JSONs (IC2 `RENDERING_NOTES.md` #5).
- Multi-source `Copy-Item` into a non-existent directory silently misplacing files (RS M05).

## Correct Solution
- Rename the asset tree to the lowercased mod id and rebuild ("moved to `assets/extrautilities/`").
- Keep texture filenames/CTM names lowercase and check them with an asset linter.
- Point item JSONs at real texture FILEs, not stitched sprite names.
- For missing GUI textures, create the destination directory and copy files individually, verifying
  each (RS M05 fix).

## Technical Explanation
The model/loader resolves a `ResourceLocation` by exact string; a case/domain mismatch raises
`FileNotFoundException` internally and the missing model is substituted. An item model referencing a
non-file sprite cannot be stitched because the stitcher only walks real texture files.

## Applicability
- Universal: yes for any 1.8.9 port on Windows (case-insensitive FS hides the bug locally but jars are
  case-sensitive).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — Extra Utilities records the asset-domain fix; Mekanism built an `asset-lint.ps1` that
reports "0 missing (372 JSON files)"; IC2 records the sprite-name rule.

## Evidence
- `extrautilities.md` §G: "asset domain mismatch `assets/extrautils/` ≠ modid `extrautilities`; moved to `assets/extrautilities/`".
- `mekanism.md` §K: "Resource lookup in jars/zips is case-sensitive → asset rename mismatch yields missing textures."
- `mekanism.md` §G FIX-6: "renamed `Teleporter.png`/`Teleporter-ctm.png` lowercase; built `PORTING/asset-lint.ps1`".
- `ic2-classic.md` §K.3: "Item JSONs must reference real texture FILEs, never stitched-only sprite names."

## Limitations
The audit could not verify every renamed file; counts (e.g. "two files missed") are doc claims.

---

# MODEL-011 — Blocks and items share one stitched atlas; non-JSON-referenced textures must be stitched explicitly

## Origin
- Original mod: Applied Energistics 1 (1.5.2→1.8.9); OpenBlocks (1.12.2→1.8.9); IC2 Classic; Thermal Expansion
- Original Minecraft version: 1.5.2, 1.7.10, 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `ae1-189.md` §K; `openblocks.md` §K/§N; `ic2-classic.md` §K.1; `thermal-expansion.md` §K (Copy A)
- Relevant section: AE1 `RENDERING.md` 3a/3b; OpenBlocks `ARCHITECTURE.md` → `### Vacuum Hopper`/`### Fan` (STANDING LESSON); IC2 `RENDERING_NOTES.md` §Source systems; Thermal `RENDERING.md` §Known deviations

## Problem
Sprites that are not referenced by any JSON model are not stitched and render as a see-through hole
(or missing). The port needed explicit stitching.

## Root Cause
1.8.9 stitches blocks and items into a **single** atlas (`getTextureType()` is gone). The stitcher
walks textures referenced by JSON models/blockstates; textures added only via a
lazily-baked model or a runtime/`IconRegister`-style path bypass that walk and are never stitched.
`TextureStitchEvent.Pre` fires once.

## Incorrect Approaches
- Assuming `IIcon`/`registerBlockIcons`/`getIcon` still drives stitching (they were replaced by JSON
  models; only JSON-referenced textures get stitched).
- Expecting lazily-baked model textures (via `ModelLoaderRegistry`) to be stitched automatically.

## Correct Solution
Register non-JSON-referenced textures on `TextureStitchEvent.Pre` (`TextureMap.registerSprite`).
The OpenBlocks "STANDING LESSON" is explicit: "Explicit `TextureStitchEvent.Pre` for lazily-baked
models". Thermal notes the single-atlas/fires-once fact.

## Technical Explanation
The vanilla/Forge stitcher builds the atlas from the model registry graph plus explicitly
registered sprites. Anything outside that graph must be registered before stitching runs.

## Applicability
- Universal: yes for 1.8.9.
- Minecraft-version-specific: 1.8.9 (single atlas; `TextureStitchEvent.Pre`).
- Forge-version-specific: Forge `TextureMap.registerSprite` semantics.
- Mod-specific: no.

## Verification
VERIFIED — OpenBlocks records the hopper fix ("Stitch lazily-baked sprites at `TextureStitchEvent.Pre`")
and labels it a standing lesson; AE1 registers non-JSON textures on `TextureStitchEvent.Pre`.

## Evidence
- `openblocks.md` §K: "Lazily-baked model textures (via `ModelLoaderRegistry`) bypass the blockstate bake and are never stitched → stitch at `TextureStitchEvent.Pre`."
- `ae1-189.md` §K: "Register non-JSON-referenced textures on `TextureStitchEvent.Pre`."
- `thermal-expansion.md` §K: "1.8.9 stitches blocks and items into one atlas; `TextureStitchEvent.Pre` fires once."
- `ic2-classic.md` §K.1: "1.8.9 has ONE texture atlas; `getTextureType()` gone."

## Limitations
`TextureStitchEvent.Pre` timing relative to model baking is not detailed beyond "fires once".

---

# MODEL-012 — The block atlas rejects non-square / format-invalid textures

## Origin
- Original mod: BuildCraft (1.5.2→1.8.9); DartCraft (1.5.2→1.8.9); Thermal Expansion (1.5.2→1.8.9); Extra Utilities (1.12.2→1.8.9)
- Original Minecraft version: 1.5.2, 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `buildcraft.md` §F.2/§K.1/§M/§N; `dartcraft.md` §K/§M; `thermal-expansion.md` §G/§K/§M; `extrautilities.md` §K/§M
- Relevant section: BuildCraft `SLICE7...` "13.1 Client-Defect Fix 1"; DartCraft `PORTING_STATUS.md` §"Key discoveries"; Thermal `RENDERING.md` §Model/asset gotchas; EU `## Milestone 12` fix rounds 5/6

## Problem
Non-square / non-power-of-two textures cause the stitcher to reject them
("broken aspect ratio and not an animation") and the texture renders missing/orange.

## Root Cause
The 1.8.9 block atlas requires square sprites unless the texture is declared as an animation via
`.png.mcmeta`. 64×32 model sheets, 18×87 sprites, etc., fail. Power-of-two square is expected.

## Incorrect Approaches
- Shipping 64×32 sheets (BuildCraft engines slice 7, hopper sheets slice 12).
- `rwtemaBlade.png` (18×87) in Extra Utilities (fails the square-sprite stitch).
- Non-square machine textures (DartCraft; Thermal).

## Correct Solution
- Rescale/pad to a square texture. BuildCraft used "nearest-neighbour row duplication of 64×32
  sheets to 64×64" so existing UVs stay valid.
- Split non-square art into a square atlas copy + a `particle` crop (Thermal `make_engine_atlas.ps1`).
- Or ship `.png.mcmeta` if it is genuinely animated (MODEL-013).

## Technical Explanation
`TextureMap`/stitcher enforces a square aspect for static sprites; non-square static sprites throw
the "broken aspect ratio and not an animation" error. Padding/duplication preserves the UV space
when the code already assumed the old dimensions.

## Applicability
- Universal: yes for 1.8.9 asset packs.
- Minecraft-version-specific: 1.8.9 stitcher.
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — BuildCraft explicitly reports the stitcher error and the 64×64 rescale; DartCraft and
EU independently document the same rejection.

## Evidence
- `buildcraft.md` §K.1: "The block atlas rejects non-square, non-animated textures ('broken aspect ratio and not an animation'); 64x32 sheets were rescaled to 64x64."
- `dartcraft.md` §K: "The stitcher rejects non-square textures without animation mcmeta."
- `extrautilities.md` §K: "Stitched sprites must be square/power-of-two; `rwtemaBlade.png` (18×87) fails the square-sprite stitch."

## Limitations
The docs do not state the exact accepted dimension set (e.g. power-of-two requirement is termed
"square/power-of-two"); treat padding strategy per-texture.

---

# MODEL-013 — Multi-frame animated textures require `.png.mcmeta` (`{"animation":{}}`)

## Origin
- Original mod: Thermal Expansion (1.5.2→1.8.9)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `thermal-expansion.md` §G/§K/§M
- Relevant section: `RENDERING.md` §Model/asset gotchas; `HANDOFF.md` §Harness notes; `PORTING_LOG.md` `S2-F1-3`/`S3-F1-1`/`S6-F2-2`

## Problem
An animated strip (height ≠ width) is rejected by the stitcher unless a `.png.mcmeta` sidecar exists.

## Root Cause
The 1.8.9 stitcher treats a non-square texture as invalid unless it is announced as an animation.
The port's fix: ship `.png.mcmeta` containing `{"animation":{}}` next to the strip.

## Incorrect Approaches
None documented beyond omitting the `.mcmeta`; the mistake recurred three times (energy-cell
liquid `S2-F1-3`, engine atlas `S3-F1-1`, buckets `S6-F2-2`).

## Correct Solution
Add the `.png.mcmeta` sidecar with `{"animation":{}}` for every multi-frame strip.

## Technical Explanation
Without the sidecar the stitcher cannot distinguish an animated strip from a wrongly-sized static
sprite and throws the "broken aspect ratio and not an animation" error (MODEL-012).

## Applicability
- Universal: yes for 1.8.9.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — Thermal records the error and fix across three separate strips.

## Evidence
- `thermal-expansion.md` §K: "Multi-frame texture (height ≠ width) must ship `.png.mcmeta` (`{"animation":{}}`) or the stitcher rejects it."
- `thermal-expansion.md` §M: "**Missing `.png.mcmeta` on an animated strip** recurs: `S2-F1-3` … `S3-F1-1` … `S6-F2-2`."

## Limitations
None material.

---

# MODEL-014 — Registering the same texture file twice orphans the first sprite

## Origin
- Original mod: Thermal Expansion (1.5.2→1.8.9)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `thermal-expansion.md` §G/§K/§M
- Relevant section: `RENDERING.md` §Known deviations; `STATE.md` §Reference notes; `PORTING_LOG.md` `CF2-9`

## Problem
A texture registered twice resolves to zero-area UVs and samples atlas (0,0), rendering as an orange
(or wrong) face. Guarded as "Never register the same texture file twice".

## Root Cause
`TextureMap.registerSprite` caches by the location **string** but looks up by the location
**object**: registering the same file twice via distinct `ResourceLocation` objects orphans the
first sprite (its UVs become zero-area). (Documented for 1.8.9 Forge.)

## Incorrect Approaches
- Registering a sprite both via a JSON model reference and again on `TextureStitchEvent.Pre`.
- Registering a sprite twice under different `ResourceLocation` object instances.

## Correct Solution
Register each texture file once; share one sprite object between keys that resolve to the same file.
Optionally resolve sprites from the owning object (e.g. Forge `Fluid.getStill()`) rather than by
icon name.

## Technical Explanation
The stitcher's string→sprite map and object→UV lookup disagree on duplicate registrations; the
duplicate entry overwrites the sprite holder so the shipped UVs are zero.

## Applicability
- Universal: yes for 1.8.9 Forge.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: `TextureMap.registerSprite` implementation.
- Mod-specific: no.

## Verification
VERIFIED — Thermal records the failure (`CF2-9`) and the guard in `RENDERING.md`.

## Evidence
- `thermal-expansion.md` §K: "`TextureMap.registerSprite` caches by location **string** but looks up by location **object**: registering the same file twice orphans the first sprite (zero-area UVs, samples atlas (0,0))."
- `thermal-expansion.md` §G: "Double texture registration orphaning a sprite (zero-area UVs → atlas (0,0) orange) — `CF2-9`".

## Limitations
The docs do not state whether the same applies to item-only textures; the observation is block-atlas.

---

# MODEL-015 — Forge fluid/custom blockstates silently ignore `custom` without `"forge_marker": 1`

## Origin
- Original mod: Thermal Expansion (1.5.2→1.8.9)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `thermal-expansion.md` §G/§K
- Relevant section: `STATE.md` §Reference notes; `PORTING_LOG.md` `S6-F1-3`

## Problem
Every fluid block loaded as water because the blockstate's `custom` data was ignored.

## Root Cause
The vanilla blockstate parser drops the `custom` object unless the file opts into Forge's extended
format with `"forge_marker": 1` at the top level. Without it, the `custom` fluid index/colour data is
discarded and the default fluid is used.

## Incorrect Approaches
None documented beyond omitting `forge_marker`.

## Correct Solution
Add `"forge_marker": 1` to any blockstate that uses Forge `custom` data (e.g. fluid-variant
blockstates), so Forge's `ForgeBlockStateV1` deserializer consumes `custom`.

## Technical Explanation
Forge's extended blockstate format is gated by `forge_marker`; the vanilla parser ignores unknown
keys, so `custom` is silently dropped and the variant falls back to defaults.

## Applicability
- Universal: yes for 1.8.9 Forge fluid/custom blockstates.
- Minecraft-version-specific: 1.8.9/1.8.x.
- Forge-version-specific: Forge `ForgeBlockStateV1`.
- Mod-specific: no.

## Verification
VERIFIED — Thermal records "every fluid loaded as water" and the fix (`S6-F1-3`).

## Evidence
- `thermal-expansion.md` §G: "Forge fluid blockstates ignoring `custom` without `"forge_marker": 1` → every fluid loaded as water — `S6-F1-3`."
- `thermal-expansion.md` §K: "Forge blockstate `custom` data needs `"forge_marker": 1`; the vanilla parser drops `custom`."

## Limitations
Only the fluid case is documented; other `custom` uses are not enumerated.

---

# MODEL-016 — Asset lint: registered blocks/items/variants → blockstate+model+texture+lang exist

## Origin
- Original mod: Actually Additions (1.11.2→1.8.9 proxy); Mekanism (1.7.10→1.8.9); Refined Storage (1.11.2→1.8.9)
- Original Minecraft version: 1.7.10 / 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `actually-additions.md` §G/§K/§N; `mekanism.md` §G/§K/§N; `refined-storage.md` §K
- Relevant section: AA `evidence/asset-lint-baseline.txt` + `PORT_PLAN.md` → `## M1` workflow + `ASSUMPTIONS.md` §Curation rule; Mekanism `BUILD_AND_DEPLOY.md` "Asset linter (Phase 5 step 7)" + `PORTING_LOG.md` FIX-6; RS `TEST_MATRIX.md` `L8.1 asset linter`

## Problem
Missing/mis-cased/mis-pathed assets (blockstates, models, textures, lang) reach runtime and render
as missingno. Manual per-file checks miss cases.

## Root Cause
The registry→asset graph is large; a registered block/item/variant can silently lack a blockstate,
model, texture or lang entry.

## Incorrect Approaches
- Spot-checking assets by eye instead of a full sweep (IC2's lesson: "84/84 rule, not spot-checks").

## Correct Solution
Run an automated asset linter that walks registered blocks/items/variants and asserts a
blockstate+model+texture+lang entry exists for each. Implementations:
- Actually Additions: `tools/asset-lint.py` — baseline "0 error(s), 0 warning(s)", 93 orphan textures;
  counts `blockstates: 71`, `item models: 308`, `model files: 495`.
- Mekanism: `PORTING/asset-lint.ps1` — case-sensitive scan of blockstate/model JSON + CTM names;
  "0 missing (372 JSON files)".
- Refined Storage: `TEST_MATRIX.md` `L8.1 asset linter`: "Script: registered blocks/items/variants →
  blockstate+model+texture+lang exist".

## Technical Explanation
The linter mirrors the loader's resolution rules (including case sensitivity and the `block/`
relative path rule) so mismatches are caught at build time.

## Applicability
- Universal: yes — recommended pre-deploy gate for any 1.8.9 port.
- Minecraft-version-specific: 1.8.9 asset layout.
- Forge-version-specific: no.
- Mod-specific: scripts differ; concept shared.

## Verification
VERIFIED — AA and Mekanism both ran it and reported clean counts; the counts are doc/evidence-file
claims.

## Evidence
- `actually-additions.md` §K (line 185): "`asset-lint-baseline.txt`: 'blockstates: 71   item models: 308   model files: 495' / '== 0 error(s), 0 warning(s) =='".
- `mekanism.md` §K: "`asset-lint.ps1` case-sensitive scan of blockstate/model JSON + CTM names; 'Currently: **0 missing** (372 JSON files).'"
- `refined-storage.md` §K: "`L8.1 asset linter`: 'Script: registered blocks/items/variants → blockstate+model+texture+lang exist'."

## Limitations
Mekanism's `TEST_MATRIX.md` still asserted the linter was "not written" (stale) — a documentation
defect. Orphan textures are reported but treated as harmless.

---

# MODEL-017 — `.lang` files are keyed by exact (case-sensitive) UPPERCASE locale filename

## Origin
- Original mod: Baubles (1.12.2→1.8.9)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `baubles-friendlychests.md` §G/§K/§M
- Relevant section: `PORTING_LOG.md` §"M3a fix: unlocalized name persisted despite lang in jar"; `PORTING_LOG.md` §M1a

## Problem
Lang entries did not apply ("unlocalized name persisted despite lang in jar") because the `.lang`
files were shipped with lowercase locale names (`en_us.lang`).

## Root Cause
1.8.9 keys mod `.lang` files by the EXACT (case-sensitive) locale filename and looks up using the
UPPERCASE locale code (`en_US`). The port had copied the 1.12+ lowercase convention.

## Incorrect Approaches
- Shipping `en_us.lang` (lowercase region) copied from 1.12+ conventions.

## Correct Solution
Rename locale files to uppercase region: all 23 files renamed to `en_US`, `de_DE`, `zh_CN`, etc.
(Ties to `pack.mcmeta` `pack_format` 1 for 1.8.9 vs 3 for 1.12.)

## Technical Explanation
`LanguageManager`/`Locale` resolves `assets/<modid>/lang/<Locale>.lang` with `Locale` = uppercase
language + underscore + uppercase country. A case mismatch means the file is never loaded and the
key falls back to the raw string.

## Applicability
- Universal: yes for 1.8.9 resource packs.
- Minecraft-version-specific: 1.8.9 uppercase; 1.12+ convention differs.
- Forge-version-specific: no.
- Mod-specific: no. (Distinct from the ActuallyAdditions issue where a capitalised `MOD_ID`
  produced a wrong key string — that is a lang-key bug, not a filename bug.)

## Verification
VERIFIED — Baubles records the fix after keying by exact filename; the file-rename is described as
applied to all 23 files.

## Evidence
- `baubles-friendlychests.md` §K: "Mod `.lang` files are keyed by EXACT (case-sensitive) locale filename; lookup uses UPPERCASE locale code (`en_US`)."
- `baubles-friendlychests.md` §M: "Language files originally shipped lowercase (`en_us.lang`) despite 1.8.9 requiring uppercase."

## Limitations
The audit could not load a client to confirm; the claim is from the port log.

---

# MODEL-018 — Item held/inventory transforms: explicit `display` required; absent `display` = identity

## Origin
- Original mod: Applied Energistics 1 (1.5.2→1.8.9); OpenBlocks (1.12.2→1.8.9); Refined Storage (1.11.2→1.8.9); Extra Utilities (1.12.2→1.8.9); IC2 Classic; BuildCraft; DartCraft; Thermal Expansion; Baubles
- Original Minecraft version: mixed (1.5.2, 1.7.10, 1.11.2, 1.12.2)
- Target Minecraft version: 1.8.9
- Source document: `refined-storage.md` §K/§G; `openblocks.md` §K/§G/§M; `ae1-189.md` §G/§K/§M; `extrautilities.md` §M/§K; `ic2-classic.md` §K.3; `buildcraft.md` §K.1/§N; `dartcraft.md` §M; `thermal-expansion.md` §G; `baubles-friendlychests.md` §K
- Relevant section: RS `RENDERING.md` `## Flat items (M01 fix, user-reported)`; OpenBlocks `PORTING_LOG.md` §"2026-09-12 — Feature: Hang Glider"; AE1 `RENDERING.md` "Client fix 1"; EU `## Milestone 3h`/barrel; IC2 `RENDERING_MIGRATION.md` §Post-deploy fix; BuildCraft `API_DELTA.md` slice 7 note 10; Thermal `SESSION_HANDOFF.md` §6; DartCraft `KNOWN_ISSUES.md` C12/C14

## Problem
Items render axis-aligned / oversized / "full-size in hand" / wrong orientation because the model
has no `display` block. A model with no `display` gets the **identity** transform on 1.8.9.

## Root Cause
1.8.9's `builtin/generated` does **not** carry the implicit hand transforms that 1.9's
`item/generated` carries. Vanilla flat items therefore ship an explicit `display` block. 3D
ItemBlock cubes without `display` render full-size in hand. Additionally,
`ForgeHooksClient.handleCameraTransforms` applies the perspective map **instead of** JSON `display`
for `IPerspectiveAwareModel` — so a smart/perspective-aware wrapper overrides `display`.

## Incorrect Approaches
- Omitting `display` (AE1; DartCraft; Refined Storage's 54 disk models; Thermal; BuildCraft).
- Copying 1.12.2 display numbers literally — 1.12.2 wraps every transform in `blockCenterToCorner`
  (a half-block frame shift absent on 1.8.9), so the numbers do not transfer (OpenBlocks
  "generated-TPP rejected": "same numbers ≠ same pixels").
- Keeping a custom `HeldBlockPerspective` instead of the vanilla block-item display (OpenBlocks
  XP Drain fix).

## Correct Solution
Copy the vanilla flat-item `display` block verbatim. The canonical 1.8.9 numbers (from
`assets/minecraft/models/item/iron_ingot.json`, also cited for `redstone`/`paper`/`diamond`):
- `thirdperson`: rotation `[-90,0,0]`, translation `[0,1,-3]`, scale `0.55`;
- `firstperson`: rotation `[0,-135,25]`, translation `[0,4,2]`, scale `1.7`.
For block-item cubes, apply the vanilla block-item `display` (BuildCraft reuses "verbatim vanilla
block-item `display`"; IC2 adds `display.thirdperson`). Refined Storage applied the same block to
"all 54 item models".

## Technical Explanation
The `display` object is the 1.8.9 perspective map (equivalent to later `ItemCameraTransforms`),
keyed by perspective (`gui`, `ground`, `fixed`, `thirdperson`, `firstperson`) with
`rotation`/`translation`/`scale`. Identity means the raw model frame is used, which for a flat
sprite is edge-on/oversized, and for a cube is full-block. Smart models can bypass it via
`IPerspectiveAwareModel` + `ForgeHooksClient.handleCameraTransforms`, which is a separate path.

## Applicability
- Universal: yes for 1.8.9 items.
- Minecraft-version-specific: 1.8.9 (later `item/generated` supplies defaults).
- Forge-version-specific: `handleCameraTransforms` behaviour is Forge's.
- Mod-specific: no.

## Verification
VERIFIED — multiple ports record user-confirmed in-game held/inventory appearance (OpenBlocks
glider "TPP CONFIRMED identical"; Refined Storage M01 user-reported; IC2 post-deploy fix).
The audit itself treats these as documentation-asserted client results.

## Evidence
- `refined-storage.md` §K: "1.8.9 `builtin/generated` does NOT carry the implicit hand transforms that 1.9's `item/generated` carries … thirdperson rotation `[-90,0,0]` translation `[0,1,-3]` scale `0.55`; firstperson rotation `[0,-135,25]` translation `[0,4,2]` scale `1.7`."
- `buildcraft.md` §K.1: "a model with no `display` gets the identity transform."
- `openblocks.md` §K: "1.12.2 wraps every display transform in `blockCenterToCorner` … absent in 1.8.9."
- `extrautilities.md` §K: "`ForgeHooksClient.handleCameraTransforms` applies the perspective map INSTEAD of JSON `display` for `IPerspectiveAwareModel`."
- `ic2-classic.md` §K.3: "3D ItemBlock cubes need `display.thirdperson` or identity transforms (full-size in hand)."

## Limitations
The "canonical" numbers are quoted from the port docs, not re-read from the vanilla jar by the
audit. Held-item orientation (roll/upright) is covered separately in the ITEM extraction
(see `09_items_inventory_equipment.md` ITEM-006/ITEM-014).

---

# MODEL-019 — JSON item model scalar `"scale"` must be a JsonArray

## Origin
- Original mod: Thermal Expansion (1.5.2→1.8.9)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `thermal-expansion.md` §G; `_HARVEST_knowledge.md` §K (line 2276)
- Relevant section: `PORTING_LOG.md` `CF1-1` / `S1-F1`

## Problem
Models written with a scalar `"scale": 0.55` fail to parse / render missing.

## Root Cause
1.8.9's model parser requires `display.<perspective>.scale` to be a JSON array (`[x,y,z]`), not a
scalar. A 1.9+ scalar form is rejected.

## Incorrect Approaches
- `"scale": 0.55` copied from a later model format.

## Correct Solution
Write `"scale": [0.55,0.55,0.55]`.

## Technical Explanation
`ModelBlock`'s `Display` deserializer reads scale as a 3-component vector; a numeric literal is a
type error.

## Applicability
- Universal: yes for 1.8.9 JSON.
- Minecraft-version-specific: 1.8.9 vs 1.9+.
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — Thermal records "Every model missingno from 1.9+ `"scale": 0.55` scalar".

## Evidence
- `thermal-expansion.md` §G: "Every model missingno from 1.9+ `"scale": 0.55` scalar (must be a JsonArray) — `S1-F1` / `CF1-1`."
- `thermal-expansion.md` §K: "Item model scalar `"scale"` must be a JsonArray."

## Limitations
None material.

---

# MODEL-020 — Register item models at end of preInit; bake runs before `init()`

## Origin
- Original mod: OpenBlocks (1.12.2→1.8.9); Baubles (1.12.2→1.8.9); DartCraft (1.5.2→1.8.9); Thermal Expansion
- Original Minecraft version: 1.5.2, 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `openblocks.md` §K; `baubles-friendlychests.md` §K; `dartcraft.md` §K; `thermal-expansion.md` §K (Copy B)
- Relevant section: OpenBlocks `ARCHITECTURE.md` → `### Hang Glider` (fix-loop 1 item 1); Baubles `PORTING_LOG.md` §M3a + `RENDERING.md` §"Item model"; DartCraft `SOURCE_MAP.md` §M02 + `PORTING_LOG.md` §"2026-09-20 — M02 B1+B2"; Thermal `SESSION_HANDOFF.md` §6

## Problem
Item models registered in `init()` (or after) never appear; the first bake already ran.

## Root Cause
The first model bake occurs in `Minecraft.startGame` before mod `init()` executes, and
`ModelLoader` bakes preInit→init. Registration after preInit is too late. There is no
`ModelRegistryEvent` on 1.8.9. `@ObjectHolder` injection happens **after** preInit, so items must be
looked up with `GameRegistry.findItem` inside preInit.

## Incorrect Approaches
- `ModelLoader.setCustomModelResourceLocation` in `init()` (Thermal `SESSION_HANDOFF.md` §6).
- Using `@ObjectHolder` fields during preInit (they are null then).

## Correct Solution
Register models (`ModelLoader.setCustomModelResourceLocation`, `ModelBakeEvent` for dynamic
models, `registerItemVariants`) at the end of preInit. Use `GameRegistry.findItem` inside preInit
when an item reference is needed before `@ObjectHolder` injection.

## Technical Explanation
The bake consumes the registration maps once; anything registered later is unseen. `@ObjectHolder`
is populated by a later FML pass, so preInit code cannot rely on it.

## Applicability
- Universal: yes for 1.8.9.
- Minecraft-version-specific: 1.8.9 (no `ModelRegistryEvent`).
- Forge-version-specific: Forge 2318 bake timing.
- Mod-specific: no.

## Verification
VERIFIED — OpenBlocks (registry timing), Baubles (`@ObjectHolder` after preInit), DartCraft
(binds moved preInit), Thermal (`init` too late).

## Evidence
- `openblocks.md` §K: "Item models register in preInit because the first bake runs in `Minecraft.startGame` before mod `init()`."
- `baubles-friendlychests.md` §K: "No `ModelRegistryEvent`; register models via `ModelLoader.setCustomModelResourceLocation` at end of preInit … `@ObjectHolder` injection happens AFTER preInit; look items up with `GameRegistry.findItem` inside preInit."
- `dartcraft.md` §K: "`ModelLoader` bakes preInit→init; binds must be in preInit."

## Limitations
None material.

---

# MODEL-021 — `ModelBakery.registerItemVariants` is required for every mesh-returnable MRL (else missingno)

## Origin
- Original mod: Refined Storage (1.11.2→1.8.9); Thermal Expansion (1.5.2→1.8.9)
- Original Minecraft version: 1.5.2, 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined-storage.md` §F/§K; `openblocks.md` §K
- Relevant section: RS `PORTING_LOG.md` `### Failure modes hit (for the record)` (Slice 5) + `PORTING_STATUS.md` `MESH LESSON 2026-10-09`

## Problem
Item models that route through a custom mesh / `IModel` return missingno because their
`ModelResourceLocation` variant was never registered.

## Root Cause
Item model resolution requires the variant name to be present in the `ModelBakery` variant map;
an MRL that is produced dynamically by a mesh definition but not registered via
`registerItemVariants`/`addVariantName` has no baked model.

## Incorrect Approaches
- Assuming a mesh definition alone registers the variant.

## Correct Solution
Call `ModelBakery.registerItemVariants` (or `ModelBakery.addVariantName`) for every mesh-returnable
MRL. OpenBlocks frames it as "plain variant strings via `ModelBakery.addVariantName` or
`registerItemVariants`". Also avoid stale registrations: Extra Utilities records a regression where
a stale `registerItemVariants` was left beside a new live registration.

## Technical Explanation
1.8.9 item model resolution is variant-string → baked model; the mesh definition only supplies
geometry once the variant resolves.

## Applicability
- Universal: yes for 1.8.9 custom item models.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge `ModelBakery`.
- Mod-specific: no.

## Verification
VERIFIED — Refined Storage records the failure mode; OpenBlocks documents the registration paths.

## Evidence
- `refined-storage.md` §F: "Missing ModelBakery.registerItemVariants for mesh MRLs = missingno".
- `refined-storage.md` §K: "`ModelBakery.registerItemVariants` is REQUIRED for every mesh-returnable MRL, else missingno."
- `openblocks.md` §K: "plain variant strings via `ModelBakery.addVariantName` or `registerItemVariants`".

## Limitations
The docs do not show the exact signature/overload used.

---

# MODEL-022 — A custom `StateMap` suppress the blockstate `inventory` variant (items become missingno)

## Origin
- Original mod: Refined Storage (1.11.2→1.8.9)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined-storage.md` §K
- Relevant section: `refined storage porting project\PORTING\PORTING_LOG.md`, `### What was done` (Slice 2)

## Problem
Items backed by a block become missingno even though the blockstate file exists.

## Root Cause
A custom `StateMap` (from a custom `IStateMapper`) suppresses the default blockstate `inventory`
variant; with it suppressed, the block→item model has no MRL and resolves to missingno.

## Incorrect Approaches
- Providing a custom state mapper without ensuring the `inventory` variant still resolves.

## Correct Solution
Ensure the item path still resolves, e.g. via `registerItemVariants`/explicit inventory mapping, so
the custom StateMap does not remove the inventory variant.

## Technical Explanation
The block→item model uses the `inventory` variant of the blockstate; a custom StateMap that maps all
states away from it removes that fallback.

## Applicability
- Universal: applies to any 1.8.9 mod combining custom state mapping with block-backed items.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge state-mapper mechanism.
- Mod-specific: no.

## Verification
PARTIALLY_VERIFIED — documented as a failure mode plus the general `registerItemVariants` fix; the
audit did not re-run the bake.

## Evidence
- `refined-storage.md` §K: "A custom `StateMap` suppresses the blockstate `inventory` variant, leaving items missingno."
- `refined-storage.md` §K: "Missing ModelBakery.registerItemVariants for mesh MRLs = missingno."

## Limitations
The exact `StateMap`/`IStateMapper` interaction is stated at a conceptual level.

---

# MODEL-023 — `IModel.bake` on 1.8.9 returns `IFlexibleBakedModel`, not `IBakedModel`

## Origin
- Original mod: Refined Storage (1.11.2→1.8.9)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined-storage.md` §F
- Relevant section: `PORTING_LOG.md` `### Failure modes hit (for the record)` (Slice 5)

## Problem
A custom `IModel` implementation failed to override because the 1.8.9 return type differs.

## Root Cause
On 1.8.9 `IModel.bake` returns `IFlexibleBakedModel`; the later `IBakedModel` return type does not
match, so the override is wrong.

## Incorrect Approaches
- Declaring `bake(...)` returning `IBakedModel` (broke the override — "initial edit broke the override").

## Correct Solution
Implement `IModel.bake` with the `IFlexibleBakedModel` return type on 1.8.9.

## Technical Explanation
`IFlexibleBakedModel` extends `IBakedModel` and carries the flexible vertex format. The interface
signature changed in a later version.

## Applicability
- Universal: any 1.8.9 custom `IModel`.
- Minecraft-version-specific: 1.8.9 (vs later `IBakedModel`).
- Forge-version-specific: Forge 2318.
- Mod-specific: no.

## Verification
PARTIALLY_VERIFIED — recorded as a failure mode and fix; no runtime quote.

## Evidence
- `refined-storage.md` §F: "1.8.9 IModel.bake returns IFlexibleBakedModel (not IBakedModel) — initial edit broke the override".

## Limitations
No code shown.

---

# MODEL-024 — Item model FILE resolution from variant names; `#inventory` stripping; `accepts()` prefix

## Origin
- Original mod: OpenBlocks (1.12.2→1.8.9); Refined Storage (1.11.2→1.8.9)
- Original Minecraft version: 1.11.2, 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `openblocks.md` §H/§K/§N; `refined-storage.md` §G
- Relevant section: OpenBlocks `PORTING_LOG.md` `## 2026-09-11 — Feature: Hang Glider (fix loop 1 …)` item b + `## … (bake mechanism VERIFIED …)` item 2; RS `PORTING_LOG.md` `## Slice 5 …` "CUSTOM LOADER NEVER FIRED (proven end-to-end)"

## Problem
Item model files did not resolve from registered variant-name strings; a custom model loader never
fired.

## Root Cause
Partially resolved in docs:
- An initial theory that `ModelResourceLocation.toString()` form (`name#inventory`) breaks file
  lookup was declared **WRONG**; Forge's `ModelBakery.java.patch` strips `#.*` before mapping to
  `domain:item/path`, so plain and MRL variant strings hit the same file.
- For a custom loader: 1.8.9 `ForgeBlockStateV1.getBlockLocation` prepends `block/`, so an
  `accepts()` that compared an unprefixed path never matched → silent vanilla fallback.
- `Root cause not established in the documentation.` for the exact mechanism by which file lookup
  was "broken" in the first probe.

## Incorrect Approaches
- Assuming the `#inventory` form breaks file lookup (disproven).
- A custom loader `accepts()` matching against a path without the `block/` prefix.

## Correct Solution
- Rely on Forge's MRL `#` stripping; register the variant strings that map to the intended file.
- For a custom loader, match against the `block/`-prefixed location (or point the blockstate at the
  intended target, e.g. `disk_drive_smart`). Refined Storage fixed it by pointing blockstates at
  `disk_drive_smart`/`disk_manipulator_smart` and splitting `_smart` to avoid a bake
  `StackOverflowError`.

## Technical Explanation
The model loader keys files by `domain:item/path` after stripping the variant marker; a custom
loader's `accepts()` runs before the default and must agree with Forge's prefixing.

## Applicability
- Universal: relevant to 1.8.9 custom model loaders / mesh definitions.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: `ForgeBlockStateV1`/`ModelBakery` patch.
- Mod-specific: the `_smart` split is Refined Storage-specific.

## Verification
PARTIALLY_VERIFIED / REJECTED for the disproven theory — OpenBlocks explicitly marks the old
`#inventory` theory WRONG ("the old … theory is WRONG"); Refined Storage proves the `accepts()`
prefix issue end-to-end.

## Evidence
- `openblocks.md` §O (line 375–376): old theory "breaks file lookup" vs later "the old … theory is WRONG."
- `openblocks.md` §K: "Forge's `ModelBakery.java.patch` strips `#.*` before mapping to `domain:item/path`."
- `refined-storage.md` §G: "1.8.9 ForgeBlockStateV1.getBlockLocation prepends 'block/' … Old accepts() never matched -> silent vanilla fallback."

## Limitations
The first-probe file-lookup failure's exact cause is not established in the docs (marked here
explicitly). Treat the "MRL # breaks lookup" claim as REJECTED.

---

# MODEL-025 — UV / atlas bleed: `uvLocked=false` and half-texel UV inset

## Origin
- Original mod: IC2 Classic (1.7.10→1.8.9); IC2C port (1.10.2→1.8.9)
- Original Minecraft version: 1.7.10 / 1.10.2
- Target Minecraft version: 1.8.9
- Source document: `ic2-classic.md` §G.2/§N
- Relevant section: `ic2 classic\TESTING.md` §M10; `...\PORTING\PORTING_STATUS.md` crop black-patch entry

## Problem
Crop/plant models bled neighbouring atlas texels (black patches / atlas bleed), and crossed plant
quads rendered double-sided/dark.

## Root Cause
Adjacent atlas sprites share edges; without an inset, sampling can catch a neighbour's texels. Crossed
plant quads also need `ao` disabled.

## Incorrect Approaches
None documented beyond the missing flags/inset.

## Correct Solution
Use `"ao": false` for crossed plant quads and `"uvLocked": false` plus a half-texel UV inset for
atlas bleed (IC2). This is a workaround for atlas edge sampling; label it a workaround.

## Technical Explanation
Inset UVs avoid sampling across the sprite boundary; disabling AO prevents direction-based shading
on crossed quads.

## Applicability
- Universal: applicable to 1.8.9 models with tightly packed sprites.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
PARTIALLY_VERIFIED — recorded as a repeated solution; the M10 user retest was "PENDING" at audit
time.

## Evidence
- `ic2-classic.md` §N: "**`ao=false` for crossed plant quads; `uvLocked=false` + half-texel UV inset for atlas bleed**".
- `ic2-classic.md` §G.2: crop black-patch/atlas-bleed hotfix.

## Limitations
User retest pending; the exact inset value ("half-texel") is qualitative.

---

# MODEL-026 — JSON encoding pitfalls: UTF-8 BOM, comma decimals, missing `uv`

## Origin
- Original mod: BuildCraft (1.5.2→1.8.9); LP/tinkers reference
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `buildcraft.md` §F.2/§M/§N; `lp-tinkers-ae1.md` §K
- Relevant section: BuildCraft `evidence/slice10_closure.txt` (silicon BOM + laser leak), `evidence/slice11_closure.txt` (builders marker comma-decimal JSON + missing `uv`); LP delta §8

## Problem
Model JSON fails to parse or renders wrong due to: a UTF-8 BOM at file start, comma decimal numbers
(e.g. `0,5` under a comma locale), or a missing `uv`.

## Root Cause
1.8.9's JSON parser rejects a leading BOM and non-dot decimals; a face with no `uv` gets a default
that may be wrong. The BOM/comma issues come from generating JSON with a locale/encoding that is not
invariant.

## Incorrect Approaches
- Generating assets with a culture that writes commas for decimals.
- Emitting files with a UTF-8 BOM.

## Correct Solution
Regenerate assets with invariant culture and BOM-free output (BuildCraft's repeated solution);
supply explicit `uv` where geometry relies on it.

## Technical Explanation
`JsonReader` chokes on the BOM byte and on `0,5`; missing `uv` triggers the default face UV which
may not reproduce the intended crop.

## Applicability
- Universal: relevant to any generated 1.8.9 asset pipeline.
- Minecraft-version-specific: 1.8.9 (LP probed: "UTF-8 BOM rejected").
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — BuildCraft records both the failures (slice 10, slice 11) and the invariant-culture /
BOM-free regeneration fix.

## Evidence
- `buildcraft.md` §F.2: "Silicon model JSON UTF-8 BOM … Builders marker comma-decimal JSON + missing `uv`".
- `buildcraft.md` §N: "**Asset regeneration with invariant culture and BOM-free output**".
- `lp-tinkers-ae1.md` §K: "Model strictness: … UTF-8 BOM rejected".

## Limitations
None material.

---

# MODEL-027 — Stale/duplicate registrations and duplicate lang keys regress assets

## Origin
- Original mod: Extra Utilities (1.12.2→1.8.9); BuildCraft (1.5.2→1.8.9)
- Original Minecraft version: 1.5.2, 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `extrautilities.md` §M; `buildcraft.md` §F.3
- Relevant section: EU `PORTING_LOG.md` `## Milestone 12` fix round 7; BuildCraft `FINAL_REPORT.md`/Phase 8 static audits "language (one defect fixed — duplicate lang …)"

## Problem
A stale `registerItemVariants` left beside a new live registration caused a regression; a duplicate
lang key was flagged by the language audit.

## Root Cause
Extra Utilities: "stale `registerItemVariants` left beside new live registration → regression" —
i.e. two competing registrations for the same variants. `Root cause not established in the
documentation.` for the duplicate-lang-key detail beyond the audit flag.

## Incorrect Approaches
- Leaving the old registration in place when adding a new one.

## Correct Solution
Remove the superseded registration; de-duplicate lang keys.

## Technical Explanation
Duplicate variant registrations can resolve to the wrong/stale model; duplicate lang keys resolve by
last-write or are flagged by the audit.

## Applicability
- Universal: hygiene rule.
- Minecraft-version-specific: no.
- Forge-version-specific: no.
- Mod-specific: yes (the specific registration/calls).

## Verification
PARTIALLY_VERIFIED — EU records the regression; BuildCraft records the duplicate-lang audit defect.
Root cause for the lang duplicate is not established.

## Evidence
- `extrautilities.md` §M: "Registration left inconsistent: M12 fix round 7 (stale `registerItemVariants` left beside new live registration → regression)."
- `buildcraft.md` §F.3: "Phase 8 static audits PASS: config, language (one defect fixed — duplicate lang …)".

## Limitations
Sparse detail.

---

## Open Questions
- The exact deserializer class/signature that throws "found both" on Forge 2318 is not quoted
  (BuildCraft/Thermal say `ModelBlock.Deserializer`; IC2 says "1.8.9's deserializer"). Confirm the
  class name against the 1.8.9 Forge source.
- Whether `builtin/generated`'s lack of implicit transforms affects the `gui` perspective as well as
  `thirdperson`/`firstperson` is not stated; ports copied the whole vanilla `display` block.
- The precise accepted texture-size rule (square only, or square power-of-two?) is not consistently
  stated; one doc says "square/power-of-two".
- `TextureStitchEvent.Pre` ordering relative to the first bake (and whether `ModelBakeEvent` retries
  stitching) is not documented.
- The exact `StateMap`/`IStateMapper` interaction that suppresses the `inventory` variant is only
  described conceptually.
- The first-probe OpenBlocks item-file-lookup failure has no established root cause in the docs.

---
