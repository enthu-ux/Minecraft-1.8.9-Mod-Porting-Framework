


################ FILE: actually-additions.md ################
## F. Known Bugs

At baseline, `PORTING\PORTING_STATUS.md` → `## Known defects at baseline (r26 fork, intentionally untouched)`:
- "`itemCrystalLightBLue`, `itemPotionRIng` name typos (fixed by M1)."
- "93 orphan textures (harmless)."
- "Update checker performs a network request on world join (upstream behaviour; config-switchable)."

Same list repeated in `PORTING\FINAL_REPORT.md` → `## Known issues`: "r26 name typos (`itemCrystalLightBLue`, `itemPotionRIng`), 93 orphan textures, update checker network call (config-switchable)."

Additional defects found *during* the port (recorded after being addressed): see G.

Upstream bug history lives in `ActuallyAdditions-1.11.2\update\changelog.md` (e.g. `# 1.11.2-r102` "Fixed dedicated servers crashing"; `# 1.11.2-r106` "Fixed cascading world gen caused by lush caves and plants"). These are upstream release notes, not current port defects.

---

## G. Previously Solved Problems

From `PORTING\PORTING_LOG.md`:

- **M0 toolchain** (`## M0 — toolchain + baseline`): original `build.gradle` targeted Forge `1.8.9-11.15.1.1764` with `jcenter()` + `http://files.minecraftforge.net/maven`, `runDir="idea"`; changed to 2318/stable_22/https/`runDir="run"`. "**Behavioural impact**: none."
- **Asset baseline findings** (`## M0 — asset baseline audit`): typos and 93 orphan textures documented.
- **SLICE 1 sub-issues** (`## SLICE 1 …`): "the `modsmods` copy was my error — that folder came from the literal path in the first brief and Prism never loads it; deleted in 1b".
- **SLICE 1b** (`## SLICE 1b — unlocalized auto-split tooltip (r29)`): tooltip showed the raw key; cause "the 1.8.9 fork's `ModUtil.MOD_ID` is `"ActuallyAdditions"` (capitalised)… I built the key as `"info."+ModUtil.MOD_ID+".gui..."`"; fix "`ModUtil.MOD_ID_LOWER`".
- **SLICE 2b** (`## SLICE 2b …`): (1) crate see-through slivers fixed via `isFullCube()`/`isOpaqueCube()` → false; (2) laser disappearing fixed by replacing the TESR with a `RenderWorldLastEvent` handler; (3) crate break particles "missingno" fixed by adding `"particle"` to the model.

Earlier fork history (`ActuallyAdditions-1.8.9\update\changelog.md`) records solved problems across `# 1.8.9-r26` … `# 1.7.10-r1` (e.g. `# 1.8.9-r25` "Fixed assets derping because of wrong capitalization").

---

## K. Reusable Technical Knowledge

**General Minecraft 1.8.9**
- Blockstate `"model"` values are prefixed with `block/` by `ForgeBlockStateV1.Variant.Deserializer#getBlockLocation`; item models resolve via `ModelBakery` to `models/item/<name>.json`. (`RENDERING.md` → `## Rules that apply to every AA ported block/item (1.8.9)`; also `PORTING_LOG.md` → `## M0 — asset baseline audit`.)
- `block/block` does not exist → use `block/cube`; `item/generated` does not exist → `builtin/generated`; `parent`+`elements` in one file is rejected; no `multipart` in 1.8.9; texture folders are `textures/blocks`/`textures/items`. (`RENDERING.md` → same heading.)
- Absent APIs in 1.8.9: `net.minecraftforge.energy.*`, Tesla, `net.minecraft.util.text.*`, `NonNullList`, `ItemStack.EMPTY`/`getCount()`, `EnumHand`, `SoundEvent`, `RegistryEvent`, `BlockStateContainer`, `net.minecraft.network.datasync.*`, `net.minecraft.util.math.*`, `getUpdateTag`/`handleUpdateTag`. (`ASSUMPTIONS.md` → `## Cross-version API facts (verified by listing/javap of forgeSrc 2318)`.)
- Package moves: `net.minecraft.util.math.BlockPos`→`net.minecraft.util.BlockPos`; `Vec3d`→`Vec3`; `RayTraceResult`→`MovingObjectPosition`. (`API_DELTA.md` → `## 0. Packages that moved`.)
- `isGlobalRenderer()` does not exist in 1.8.9 → a TESR is frustum-culled; global rendering must use `RenderWorldLastEvent`. (`PORTING_LOG.md` → `## SLICE 2b …` item 2.)

**General Forge 1.8.9**
- `SimpleNetworkWrapper` / `IMessage` / `MessageContext` identical; main-thread scheduling via `IThreadListener#addScheduledTask`. (`API_DELTA.md` → `## 6. Networking`.)
- Registries use `GameRegistry.registerBlock/registerItem` + `setRegistryName`; `@ObjectHolder` present; `FMLMissingMappingsEvent` + `MissingMapping.remap` present. (`API_DELTA.md` → `## 8. Registries / lifecycle`.)
- `net.minecraftforge.items.*` and `net.minecraftforge.fluids.*` present; `ItemStackHandler` signatures identical. (`API_DELTA.md` → `## 2.` and `## 5.`; `## 13.`.)
- Dedicated-server smoke harness facts: "only reliably keeps **chunk (0,0)** loaded", console command queue is rate-limited, and "`Done (...)` is **localised** (`Done (3,462s)!`), so the readiness regex must accept `,`". (`PORTING_LOG.md` → `## M0 — dedicated-server smoke test`, Harness notes.)
- `SoundEvent` has no 1.8.9 equivalent → use string sound names (`World#playSoundEffect`, `playSoundAtEntity`). (`API_DELTA.md` → `## 7. Sounds`.)
- No attack cooldown / `getCooledAttackStrength` in 1.8.9. (`API_DELTA.md` → `## 10. Items / tools / interaction`.)

**Version-specific (this port)**
- Toolchain `JAVA_HOME='C:\Program Files\Eclipse Adoptium\jdk-8.0.492.9-hotspot'`; Forge jar for symbol lookups at `~/.gradle/caches/.../forgeSrc-1.8.9-11.15.1.2318-1.8.9.jar`; pre-extracted index `%TEMP%\aa\forgeSrc_list.txt`. (`STATE.md` → `## Environment reminders (never re-learn these)`.)
- "**Never** `gradlew clean` (destroys reusable Mc sources). Delete `build/classes|libs|resources` only." (`STATE.md` → same heading.)
- Runtime truth = Prism instance `1.8.9(1)` (MC 1.8.9 + Forge 11.15.1.2318); "Deploy target: … PrismLauncher\instances\1.8.9(1)\minecraft\mods -- the ONLY deploy target." (`STATE.md` → same heading.)

**Mod-specific**
- `ModUtil.MOD_ID` is capitalised (`"ActuallyAdditions"`) while lang keys use lowercase (`MOD_ID_LOWER`); mixing them breaks localisation. (`PORTING_LOG.md` → `## SLICE 1b …`.)
- r26 registry names are camelCase (`block_coal_generator` is 1.11.2 snake_case); `BlockBase` uses `PropertyInteger meta`, `getStateFromMeta`/`getMetaFromState`. (`ARCHITECTURE.md`; `API_DELTA.md` → `## 3. Blocks / states`; `reobf-javap-last.txt`.)
- CoFH RF API is already vendored in `src/main/java/cofh/api/energy`. (`DEPENDENCIES.md`; `ASSUMPTIONS.md`.)

---

## M. Repeated Mistakes

- **Localisation key built from capitalised MOD_ID**: `PORTING_LOG.md` → `## SLICE 1b` ("the 1.8.9 fork's `ModUtil.MOD_ID` is capitalised … Nothing was missing from the jar — the key string was wrong").
- **Wrong deploy folder name (`modsmods`)**: `PORTING_LOG.md` → `## SLICE 1` ("the `modsmods` copy was my error").
- **First-attempt laser rendering approach (per-endpoint TESR) failed** and had to be redone: `PORTING_LOG.md` → `## SLICE 2` (TESR registered) vs `## SLICE 2b` item 2 ("removed the TESR (`RenderLaserRelay` deleted, registration removed)").
- **Model/texture replaced then partially rolled back**: `PORTING_LOG.md` → `## SLICE 2` documents replacing and deleting `blockLaserRelayWithWindow.json` / `blockGiantChest.png`; `## SLICE 2b` then adds a `"particle"` texture to the same crate model because break particles broke.

(These are the only "mistake" narratives present; the docs frame most entries as first-pass fixes, not recurrences.)

---

## N. Repeated Solutions

- **Substitute Forge Energy with the vendored CoFH RF `IEnergyStorage`** — recommended in four places (L, above).
- **Use the fork's description-packet path (`getDescriptionPacket` → `S35PacketUpdateTileEntity`)** — `ARCHITECTURE.md` item 3; `API_DELTA.md` → `## 4`; `PORT_PLAN.md` → `## M2`.
- **`ItemStackHandlerCustom` on top of 1.8.9 `ItemStackHandler`** — `ARCHITECTURE.md` layer list; `API_DELTA.md` → `## 2`; `PORT_PLAN.md` → `## M2`; `FEATURE_LEDGER.md` → row C4.
- **Reuse of r26 camelCase naming for new content** — `ASSUMPTIONS.md` → `## Naming decision`; `PORT_PLAN.md` → `## M1` step 4; `PORTING_LOG.md` → `## SLICE 2` ("r26 naming, r26 folder conventions kept").
- **Baseline verification loop (build → jar verify → asset lint → deploy → user test → docs)** — `PORT_PLAN.md` → `## M1` workflow; `ASSUMPTIONS.md` → `## Curation rule`; repeated verbatim in each `PORTING_LOG.md` "Verified" paragraph.

---

## O. Unverified Assumptions

- **Client behaviour is unverified**: `STATE.md` → `## Gate log` row 0c "**N/A by instruction** … client rows are UNVERIFIED-CLIENT until user test"; `SLICE.md` "awaiting client test"; `PORTING_LOG.md` → SLICE entries "Client visual check pending" / "NOT yet verified in-game".
- **Mission parameters not supplied in brief** are assumed from evidence: `ASSUMPTIONS.md` → `## Mission parameters` (e.g. MOD_VERSION `1.8.9-r27`, SCOPED "Curated backport", PRIORITIES P0/P1/P2 "infer from brief").
- **API_DELTA `**I**` (inferred) rows** are explicitly "inferred from the 1.8.9 source idiom; must be re-confirmed at the use site before compiling" (`API_DELTA.md` → `## Legend`). Examples: `MathHelper`, `ChunkPos`→`ChunkCoordIntPair`, `StatCollector`, `Block#getActualState`, `Block#getDrops`, `Item.ToolMaterial`, `BufferBuilder`→`WorldRenderer`, `ItemArmor` ctor.
- **Baseline adjudged "source-derived" without running 1.11.2**: `STATE.md` → `## Gate log` row 0d "**PASS (source-derived)** … running the 1.11.2 mod for observation was not performed (no 1.11.2 instance present)".
- **Rendering open questions pending resolution**: `RENDERING.md` → `## Open questions to verify when the first TESR lands`.
- **r31 build/boot not re-evidenced**: `artifact-last.txt` is r31, but the only smoke server result is r27 (`smoke-server-result.txt`); no r31 server/log evidence found.

---



################ FILE: ae1-189.md ################
## F. Known Bugs

From `PORTING_STATUS.md` H2 "Known bugs" (all described as "deployed and awaiting retest"):
- "**Client fix 5 deployed and awaiting retest**: the ME Drive was still see-through as an item and showed stray coloured dots / dark see-through holes on the panel."
- "**Client fix 4 deployed and awaiting retest**: slice-5 machines always faced north, the ME Drive looked full when empty, and powered terminals/monitors emitted no light."
- "**Quartz-glass frame renderer deployed and awaiting retest**: slice 2 had deferred the 1.5.2 quartz-glass special renderer, so Quartz Glass and Vibrant Quartz Glass rendered as a bare translucent cube with no frame."
- "**Slices 4/5 client fix 3 is deployed and awaiting retest**: the second client run showed the storage bus / level emitter hit box was only the cable core (hard to break), the colourless base \"ME Cable\" was missing and every cable was named \"ME Cable\"."
- "The earlier client fix 2 … is superseded by fix 3."; "The earlier client fix 1 … is superseded by fixes 2-3."

Other recorded bugs/incidents:
- **Server crash** `run\crash-reports\crash-2026-11-29_15.35.48-server.txt`: "Description: Exception in server tick loop … java.lang.RuntimeException: Tile has no world. at appeng.api.TileRef.<init> … at appeng.common.Slice4SelfTest.run". (Historical; from a temporary Slice4 self-test harness.)
- **Single-player grid never formed (fixed)** — `STATE.md` H4 "Root-cause fix 3b-4": "the controller stayed at 0. The dedicated server … always worked, which is why every smoke passed."
- **Reobf crash (fixed)** — `STATE.md` H4 "Crash fix 3b-5": "the interface call threw `AbstractMethodError` once the single-player grid actually ran."
- **Client rendering defects (fixed in fixes 1–5)** — `STATE.md` Slice 3a client fixes 1–3 (missing-model magenta/black particles, black/white controller, full-block cable hitbox, flat cable items); `PORTING_LOG.md` client fixes 2–5.
- **Known log noise (not a mod bug)** — `STATE.md` Slice 3b client: "only the known Forge offline version-check `JsonSyntaxException` and Forge's splash debug header."

---

## G. Previously Solved Problems

- **Missing `done` from `item/generated`** → use `builtin/generated` + display transforms — `RENDERING.md` "Client fix 1"; `STATE.md` H2 "HANDOFF" "Trap to remember".
- **Blockstate `block/` prefix doubled** → refs relative to `models/block/` — `API_DELTA.md` §9; `STATE.md` Slice 3a fix 2(b).
- **Controller meter seam** → panel + overlay coplanar — `STATE.md` Slice 3a fix 2(b).
- **Controller item front invisible** → opaque composited `controllerfront.png` — `STATE.md` Slice 3a fix 2(c).
- **Cable hit box full-block** → `setBlockBoundsBasedOnState` small box — `STATE.md` Slice 3a fix 3(a).
- **Cable items flat sprites** → 3D bar JSON models — `STATE.md` Slice 3a fix 3(b).
- **Break particles always `block_side`** → per-variant model location + `getParticleTexture()` — `STATE.md` Slice 3a fix 3(c).
- **Base ME cable missing / storage bus single-pass** → two-pass 0.11 core + 0.18 sleeve — `PORTING_LOG.md` "Client fix 2" Root cause/fix.
- **Missing colourless cable / wrong names** → `BlockColorlessCable` meta 14 + colour suffix — `PORTING_LOG.md` "Client fix 3".
- **Drive item see-through / stray dots** → opaque `blockdriveface` item front + `blockhddrivefront` block front + half-texel-inset indicator — `PORTING_LOG.md` "Client fix 5".
- **Powered machines no light** → re-run light engine on power change — `PORTING_STATUS.md` "Known bugs" fix 4.
- **Out-of-date source; server-only tests passing while single-player broken** → `getEffectiveSide()` — `STATE.md` "Root-cause fix 3b-4".
- **Earlier 1.7.10 port**: inventory ISBRH recursion (`StackOverflowError: Rendering item`) → manual Tessellator box; chunk-load stack overflow → guard unloaded chunks — `ae1\port-1.7.10\PORTING\PORTING_LOG.md` H3 "Client crash fix 3-1" and "Client fix 3-3".

---

## K. Reusable Technical Knowledge

### General MC 1.8.9
- Item models: "1.8.9 has **no** `models/item/generated.json`. Flat item models must parent `builtin/generated` and carry the vanilla item `display.thirdperson` / `display.firstperson` transforms; `item/generated` resolves to the missing model (missingno, huge in hand)." — `RENDERING.md` "Client fix 1"; reinforced `STATE.md` HANDOFF "Trap to remember".
- Blockstate model refs are relative to `models/block/`: use `appliedenergistics:controller`, not `...:block/controller`. — `RENDERING.md` "Implemented in slice 3a"; `API_DELTA.md` §9.
- `GameData.addPrefix` lowercases the active mod id → registry name `appliedenergistics:<name>`, assets under `assets/appliedenergistics/`. — `ASSUMPTIONS.md` §3; `API_DELTA.md` §7.
- Register non-JSON-referenced textures on `TextureStitchEvent.Pre`. — `RENDERING.md` 3a/3b.
- Forge event-bus handlers must be registered as instances; registering a `Class` silently fails. — `API_DELTA.md` §3 (project rule 15).
- `IInventory` gained `removeStackFromSlot`, `openInventory`, `closeInventory`, `getField/setField/getFieldCount`, `clear`; `ISidedInventory` uses `EnumFacing`; `onInventoryChanged`→`markDirty`. — `API_DELTA.md` §1; `ARCHITECTURE.md` #5.
- `Block.getRenderType()` is `-1` for `BlockContainer` unless overridden. — `API_DELTA.md` §1.
- `PropertyInteger.create(String,int,int)`. — `API_DELTA.md` §1.
- `LayerHeldItem` applies an extra 0.375 scale to `renderType == 2` ItemBlocks; do not double-apply. — `RENDERING.md` "Model rules".
- TESR lighting: use `GlStateManager.pushAttrib/popAttrib` where the source disabled lighting. — `RENDERING.md` "Lighting / layers".

### General Forge
- `ChestGenHooks`, `WeightedRandomChestContent`, `VillagerRegistry`, `WorldGenMinable` still exist in 1.8.9 and are reused. — `API_DELTA.md` §1.
- `SimpleNetworkWrapper` API (`registerMessage`, `sendToServer/All/To/AllAround/Dimension`); handlers use `IThreadListener.addScheduledTask`. — `API_DELTA.md` §2.
- Offline Forge version-check `JsonSyntaxException` is expected noise, excluded from log audits. — `STATE.md` Slice 3b client; `ae1\port-1.7.10\PORTING\PORTING_LOG.md` H2 "Dedicated server".
- **Reobf trap**: an interface re-declaring a vanilla-inherited method (`getWorld` → `func_145831_w`) throws `AbstractMethodError` in the production jar; dev-jar smokes cannot catch it. — `STATE.md` "Crash fix 3b-5".
- **Physical vs logical side**: `FMLCommonHandler.getSide()` is the physical side; use `getEffectiveSide()` (thread-based) in single-player. — `STATE.md` "Root-cause fix 3b-4".
- Two event buses: FML lifecycle vs `MinecraftForge.EVENT_BUS`. — `API_DELTA.md` §3.

### Version-specific (1.5.2 → 1.8.9)
- `cpw.mods.fml.*` → `net.minecraftforge.fml.*` (310 imports). — `API_DELTA.md` §1.
- `ForgeDirection` → `EnumFacing`; `ChunkCoordinates` → `BlockPos`; `TileEntity.xCoord/yCoord/zCoord` → `getPos()`. — `API_DELTA.md` §1.
- `World.getBlockMetadata(x,y,z)` absent; derive from `IBlockState`. — `API_DELTA.md` §2.
- `AxisAlignedBB` and `Vec3` are immutable (`new AxisAlignedBB(...)` / `new Vec3(...)`). — `API_DELTA.md` §1.
- `ItemStack.writeToNBT` writes the inner item `id` as a registry-name String (cross-version SAVE_COMPAT = no). — `API_DELTA.md` §11.
- `Configuration` package move; `Configuration.getBlock/getItem` (numeric ids) have **NO EQUIVALENT** → registry names. — `API_DELTA.md` §7.
- `@PreInit/@Init/@PostInit` → `@Mod.EventHandler` + FML events. — `API_DELTA.md` §1/§7.
- `FaceBakery` U convention requires reversing some sprite U rectangles. — `API_DELTA.md` §17.

### Mod-specific
- 1.5.2 cable is **two passes**: 0.11 coloured (or `MECableClear` when uncoloured) core + 0.18 `MECable` sleeve that appears only next to a non-cable node (`isCovered`). — `PORTING_LOG.md` "Client fix 2" Root cause.
- Preserved metadata orders: `blockMultiA` (7 coloured cables + controller), `blockMultiB` (storage bus B9, IO port B10, crafting monitor B11, storage monitor B12, colourless cable meta 14, fuzzy bus B15), `blockMultiC` (5 cell, 6 relay), `blockWorld` (0–9). — `STATE.md` Slices 2/3a/3b/4/5.
- Cell NBT keys preserved: `it/ic/#n/@n/PF/PF#n/PN/FP/fz/wb`; drive `#n`+`r`+`priority`; chest `storagecell`/`buffer`/`rotation`/`priority`; etc. — `PORTING_LOG.md` "Slice 4".
- Energy numbers: energy cell 200,000 ME; controller buffer 10000 and drain `6 + cables/16` per tick. — `STATE.md` Slice 3b; `FEATURES.md` "Known source behaviours to preserve".
- 1.5.2 storage bus uses `IOBusCollision(0.1,…)`, level emitter `IOBusCollision(0.4,…)`. — `API_DELTA.md` §14.
- 1.5.2 `AppEngMultiItemBlock.getItemDisplayName` appends `" - " + AppEng.Colors.<colour>` for `IColoredMETile`. — `API_DELTA.md` §14.
- 1.6.4/1.5.2 mod id `AppliedEnergistics`, coremod id `AppliedEnergistics-Core`. — `ae1\port-1.7.10\PORTING\DEPENDENCIES.md` H2 "Compatibility contract".

---

## M. Repeated Mistakes

Across the 1.8.9 port:
- **Using a transparent/overlay texture as a static item/front face leaves it hollow/invisible** — controller item front (`STATE.md` Slice 3a fix 2(c)); ME Drive item see-through (`PORTING_LOG.md` "Client fix 5"). Stated rule: "A static item front must be fully opaque" (`RENDERING.md` "Model rules").
- **Porting only one pass of a multi-pass renderer** — base ME cable / storage bus sleeve missing (`PORTING_LOG.md` "Client fix 2" Root cause).
- **Flat items keep regressing to the wrong model parent** — `item/generated` vs `builtin/generated` (`RENDERING.md` "Client fix 1"; `STATE.md` HANDOFF "Trap to remember").
- **Blockstate model-ref prefix confusion** (`block/` doubling) — `STATE.md` Slice 3a fix 2(a); `RENDERING.md` "Model rules".
- **Full-block hit box for sub-block parts** — cable hit box (`STATE.md` Slice 3a fix 3(a)); storage bus/level emitter hit box (`PORTING_LOG.md` "Client fix 3").
- **Documentation lagging the deployed artifact** — see P (README/PORTING_STATUS/STATE resume checklist vs latest fix).
- **Server smoke passes while single-player is broken** — `STATE.md` "Root-cause fix 3b-4".

Across the 1.7.10 port (independent, but same classes of error):
- **ISBRH inventory-render recursion** (`StackOverflowError: Rendering item`) — `ae1\port-1.7.10\PORTING\PORTING_LOG.md` "Client crash fix 3-1".
- **Stale persisted connection mask** and **full-block cable hit box** — `…PORTING_LOG.md` "Client fix 3-2".
- **Chunk-load stack overflow from neighbour probing in `validate()`** — `…PORTING_LOG.md` "Client fix 3-3".
- **Glass frame renderer / pillar UV / matrix-frame renderer deferred** — `…STATE.md` Slice 2 "Known slice-2 rendering deviations".

---

## N. Repeated Solutions

- **Keep metadata meanings identical via a `variant`/`IProperty` mechanism** — both ports (`AE-1.8.9\PORTING\ARCHITECTURE.md` #1; `ae1\port-1.7.10\PORTING\PORTING_LOG.md` Slice 2/3).
- **Reuse exact 1.5.2/1.6.4 geometry/UVs** (0.11 core, 0.18 sleeve, per-face UV crop) — `AE-1.8.9\PORTING\RENDERING.md`; `ae1\port-1.7.10\PORTING\RENDERING.md` "Preserve the source's exact coordinates".
- **Unlisted state properties + `ModelBakeEvent` replacement** (1.8.9) vs **ISBRH/TESR** (1.7.10) — the same dynamic-geometry problem solved per target.
- **Copy textures byte-identically with lowercase names** — `RENDERING.md` "Texture handling".
- **Offline Gradle build + artifact verify + headless scripted smoke + log audit + Prism hash-verified deploy** — both ports (`README.md`; `ae1\port-1.7.10\PORTING\TEST_MATRIX.md` H2 "Methods").
- **Guard client-only classes behind `@SideOnly(Side.CLIENT)` + sided proxy** — both (`ARCHITECTURE.md` Invariants; `ae1\…DEPENDENCIES.md`).
- **Opaque composited texture for a static front; opaque backing behind dynamic overlays** — `PORTING_LOG.md` "Client fix 5" (grid-coloured backing).
- **Guard chunk-unloaded neighbours before probing** — `ae1\port-1.7.10\PORTING\PORTING_LOG.md` "Client fix 3-3".

---

## O. Unverified Assumptions

- `ASSUMPTIONS.md` §2 (explicit "**ASSUMED**"): "faithful port, not rewrite" preserves 1.5.2 gameplay numbers/NBT/registry/GUIs/recipes/energy; the 13 integrations are separate features (soft-depend/drop); creative tab name/lang key preserved.
- `ASSUMPTIONS.md` §3: resource-domain layout is "**ASSUMED** … safe, conventional 1.8.9 layout and will be proven by the first asset smoke test".
- `ASSUMPTIONS.md` §4: "**ASSUMED**: 124 searge ids have client/server naming conflicts … The script keeps the client-side name."
- `ASSUMPTIONS.md` §5–§7: SAVE_COMPAT = no; environment assumptions (JDK 8 only; offline builds; forbidden `runClient`).
- `ASSUMPTIONS.md` §6: permission "**Not stated**".
- `FEATURE_LEDGER.md` "Top risks" (predictive risks, unproven until executed).
- `DEPENDENCIES.md`: each integration "Action (planned)" / "verify API" — planned, not verified.
- Earlier port: `ae1\port-1.7.10\PORTING\ASSUMPTIONS.md` §Behavioural assumptions 1–6 (incl. `field_82253_i` = 1.7.10 `field_146123_n`/`hovered`; "Config keys for numeric block/item IDs are obsolete").

---



################ FILE: baubles-friendlychests.md ################
## F. Known Bugs
- `PORTING_STATUS.md` §"Known issues / standing user decisions": equip/unequip sounds SILENT (accepted); 8th slot temporary.
- `PORTING_LOG.md` §"M3b investigation (no change): death-drop distance perception" — reported as perception, "No systematic difference exists... perceived distance is small-sample RNG"; user-accepted, no fix.
- No confirmed functional bug is recorded as open; prior bugs are logged as fixed (see §G). `FEATURES.md` row: "Slot sync + autosync ... code-verified, no desync reported" (report-based, not test-proven — see §O).

## G. Previously Solved Problems
All cited from `baubles/Baubles 1.8.9/PORTING_LOG.md` unless noted.
- M2 fix 1 — Forge dependency gate case: "The mod baubles requires mods [forge]" fixed by "required-after:Forge@[11.15.1.2318,);" (§"M2 fix 1").
- M2 fix 2 — flat ring right-click no-op: "the nested-Item subscription never fires... the fix uses the proven channel"; `itemCapabilityAttach` re-subscribed to the parent `AttachCapabilitiesEvent` (§"M2 fix 2").
- M3a fix — lang filenames: "all 23 files renamed to uppercase region (en_US, de_DE, zh_CN, ...)" after keying by exact filename (§"M3a fix: unlocalized name persisted despite lang in jar").
- M3b fix — GUI double-dim: "1.8.9 GuiContainer.drawScreen dims the background itself... so the dim applied twice"; fixed by dropping explicit `drawDefaultBackground()` (§"M3b fix: baubles GUI background darker than vanilla").
- Held-size (missingno placeholder) resolved by real flat model (`PORTING_LOG.md` §M3a; `RENDERING.md` §"Item model (`ring.json`)").
- Slot-7 icon divider artifact repainted to `c6c6c6` (`PORTING_LOG.md` §"M3b fix 2"; `RENDERING.md` §Textures).
- `Slot.onPickupFromSlot` return-type memory error: "1.8.9 `Slot.onPickupFromSlot` returns void (not ItemStack) - fixed and rebuilt (evidence-beats-memory applied)." (§"M2 verification evidence").

## K. Reusable Technical Knowledge

### General Minecraft 1.8.9
- `ItemStack` has no `isEmpty()` and no `EMPTY`; empty slots hold `null` (`PORTING_LOG.md` §M1b item 1; `DEPENDENCIES.md`/`ARCHITECTURE.md` §adaptations item 4).
- `IInventory` has no `isEmpty()`; no `ITextComponent` (use `IChatComponent`/`ChatComponentText`) (`PORTING_LOG.md` §M1b item 3).
- `Capability` has no `cast()`; use unchecked `(T)` cast (`PORTING_LOG.md` §"Pre-verified for M2").
- `AttachCapabilitiesEvent` is not generic; `AttachCapabilitiesEvent.Item.getObject()` returns the `Item`, use `getItemStack()` (`PORTING_LOG.md` §"Pre-verified for M2"; §Events).
- Nested `AttachCapabilitiesEvent.Item` subscription never fires; subscribe to the parent and filter `instanceof Item` (`PORTING_LOG.md` §"M2 fix 2"; `ARCHITECTURE.md` §adaptations item 3).
- No `ModelRegistryEvent`; register models via `ModelLoader.setCustomModelResourceLocation` at end of preInit (`PORTING_LOG.md` §M3a; `RENDERING.md` §"Item model").
- `@ObjectHolder` injection happens AFTER preInit; look items up with `GameRegistry.findItem` inside preInit (`PORTING_LOG.md` §M3a; `RENDERING.md` §"Item model").
- Mod `.lang` files are keyed by EXACT (case-sensitive) locale filename; lookup uses UPPERCASE locale code (`en_US`) (`PORTING_LOG.md` §"M3a fix").
- `GuiContainer.drawScreen` dims the background itself (avoid a second `drawDefaultBackground()`) (`PORTING_LOG.md` §"M3b fix").
- `GuiContainer` has no `getGuiLeft`/`getGuiTop` (protected fields) and no `renderHoveredToolTip`; hovered tooltip is rendered inside `super.drawScreen` (`PORTING_LOG.md` §GUI).
- `GuiButton.drawButton(Minecraft,int,int)` is 3-arg (no partialTicks) (`PORTING_LOG.md` §GUI).
- `Slot.onPickupFromSlot` returns void (`PORTING_LOG.md` §"M2 verification evidence").
- General names: `isUseableByPlayer`, `mc.thePlayer`, `Potion.digSpeed`, `Potion.invisibility` replace 1.12 counterparts (`PORTING_LOG.md` §M1b/§M2/§M3b).

### General Forge
- On 1.8.9 the Forge mod ID is capital-`Forge` (case-sensitive dependency lookup) (`PORTING_LOG.md` §"M2 fix 1"; `DEPENDENCIES.md` §Required).
- `CapabilityManager.register(Class, IStorage, Callable)` exists; lambda works (`PORTING_LOG.md` §"Pre-verified for M2").
- `ItemStackHandler.serializeNBT/deserializeNBT` use `"Items"`/`"Size"` keys (`PORTING_LOG.md` §M1b item 2).

### Version-Specific
- `ITextComponent`→`IChatComponent`, `TextComponentTranslation`→`ChatComponentTranslation`, `TextFormatting`→`EnumChatFormatting` (`PORTING_LOG.md` §M1b, §Command, §Client proxy).
- `MobEffects.HASTE`→`Potion.digSpeed.id`, `MobEffects.INVISIBILITY`→`Potion.invisibility` (`PORTING_LOG.md` §ItemRing, §Render layer).
- Command method renames: `getName/getUsage/getAliases/execute`→`getCommandName/getCommandUsage/getCommandAliases/processCommand` (`PORTING_LOG.md` §Command).
- `pack.mcmeta` `pack_format` 1 for 1.8.9 vs 3 for 1.12 (`PORTING_LOG.md` §M1a).
- `ModelResourceLocation` package `net.minecraft.client.resources.model` on 1.8.9 (`PORTING_LOG.md` §M3a).
- `item/generated` model parent does not exist; use `builtin/generated` (`RENDERING.md` §"Item model").

### Mod-Specific
- Equip/unequip sound `ITEM_ARMOR_EQUIP_DIAMOND` has no 1.8.9 equivalent → stays silent (`FEATURES.md`; `PORTING_LOG.md` §ItemRing).
- Binding-curse armor lock dropped (no curses on 1.8.9) (`FEATURES.md`; `PORTING_LOG.md` §Container + slots).
- Offhand/shield slot dropped (no offhand on 1.8.9); position (96,62) reused for the 8th ring slot (`ARCHITECTURE.md` §adaptations items 1–2).

## M. Repeated Mistakes
- Language files originally shipped lowercase (`en_us.lang`) despite 1.8.9 requiring uppercase — described as copied from the 1.12+ convention (`PORTING_LOG.md` §"M3a fix").
- Registering config listener statically: "static Class registration silently fails on 1.8.9 per env rule" (`PORTING_LOG.md` §Config).
- Contents of the M3a fix list (e.g. "lang files were simply not ported yet") indicate assets were initially omitted and had to be pulled forward (`PORTING_LOG.md` §M3a).

## N. Repeated Solutions
- Transparent-RGB flood-fill for textures applied to both `ring.png` (verified a no-op) and `expanded_inventory.png` (needed) (`RENDERING.md` §Textures; `PORTING_LOG.md` §M3a and §M3b GUI).
- Two-direction `javap` reobf verification repeated at M1, M2, M3b (`PORTING_LOG.md` §"M1/M2/M3b verification evidence").
- SHA256 computed before and after copy to Prism, with "no Gradle op between verification and deployment", repeated every deploy (`PORTING_LOG.md` §M1/M2 deployment notes).
- "Evidence-beats-memory" rebuild-on-compile-error loop (`PORTING_LOG.md` §"M2 verification evidence").

## O. Unverified Assumptions
- `baubles/Baubles 1.8.9/FEATURES.md` §intro claims "All user-verified ... unless noted", yet several rows are only "code-verified": clone on death/dimension ("code-verified (death path user-tested)"), slot sync + autosync ("code-verified, no desync reported"), config toggle + GUI ("code-verified").
- "no desync reported" is an absence-of-report, not a positive test result (`FEATURES.md`).
- Dedicated-server safety is asserted from an integrated-server load, not a real dedicated server (`FEATURES.md` end note).
- `ARCHITECTURE.md` §adaptations item 3 states the nested-Item subscription "provably never fires on 1.8.9", but `PORTING_LOG.md` §"M2 fix 2" says the exact mechanism is "unresolved" (see §P).
- `PORTING_LOG.md` §"M3b fix 2" asserts slot-count paths "key off `getSlots()`/slotShift/BAUBLE_SLOTS (verified)" and that old 7-slot NBT stays loadable — stated as verified by inspection, not runtime save/load test.

## F. Known Bugs
- `docs/PORT_STATUS.md` §"Known problems": "None confirmed. Untested areas tracked in `KNOWN_ISSUES.md`."
- Split-second pairing delay: `docs/PORTING_LOG.md` §"Session 7": "a split-second visual delay before two placed chests render connected"; analyzed as vanilla-parity, "no change made".
- Earlier bugs are documented as resolved: client-render singles (Session 6), migration splits (Session 8), migration never ran (Session 9), contamination false alarm (Session 10) — see §G.

## G. Previously Solved Problems
All cited from `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` unless noted.
- Compile errors from 1.8.9 API gaps (§"Session 3"): "43 compile errors, all in predicted 1.8.9-gap spots" — e.g. `util.math.BlockPos`→`util.BlockPos`; `FMLLaunchHandler.isDeobfuscatedEnvironment` absent → `Launch.blackboard`; `WorldEvent.getWorld()` absent → `event.world`; `IChunkProvider.getLoadedChunk` absent → `ChunkProviderServer chunkExists+provideChunk`.
- Mod-construction crash (§"Session 4"): FML `JavaAdapter` "requires a public @Mod constructor, ours was `private`"; fixed to public.
- Client renders singles / server pairs (§"Session 6"): root cause `isChestAt` read `tile.getBlockMetadata()` (render-stripped on client); fixed to read raw `tile.blockMetadata` via AT `TileEntity.field_145847_g`.
- Migration split pre-mod doubles (§"Session 8"): fixer rewritten to "tryPair tries all 4 directions"; predecessor only tried two sides.
- Migration never ran (§"Session 9"): "`register(Class)` inspects `java.lang.Class`'s methods, finds no @SubscribeEvent, and registers NOTHING — silently." Fixed with public constructor + instance `@SubscribeEvent` methods + `register(new ChestMigrationHandler())`.
- Contaminated-fixture false alarm (§"Session 10"): "no code change — the flag design is airtight on a normal timeline"; recipe given for a clean retest.
- Break-one-half verified (§"Session 12"): "survivor renders/opens as a correct single."

## K. Reusable Technical Knowledge

### General Minecraft 1.8.9
- No `getStateForPlacement`; placement is `onBlockPlaced` + `onBlockPlacedBy` (`ARCHITECTURE.md` §3; `PORTING_LOG.md` §"Session 2").
- `onNeighborBlockChange(World, BlockPos, IBlockState, Block)` has no `fromPos` (`ARCHITECTURE.md` §3; `PORTING_LOG.md` §"Session 2").
- Bounds via `setBlockBoundsBasedOnState(IBlockAccess, BlockPos)`; no AABB fields (`ARCHITECTURE.md` §3).
- `getLockableContainer(World, BlockPos)` replaces `getContainer(...)`; no `allowBlocking` param (`ARCHITECTURE.md` §3).
- Meta uses 3D `getIndex()`; port encodes `getHorizontalIndex() | type<<2` (`ARCHITECTURE.md` §3).
- `createBlockState(): BlockState` (class renamed in 1.9+) (`ARCHITECTURE.md` §3).
- `hasWorldObj()` replaces `hasWorld()` (`ARCHITECTURE.md` §3).
- Trapped chest is `new BlockChest(1)` — same class, zero vanilla subclasses (`ARCHITECTURE.md` §3).
- `util.math.BlockPos` → `util.BlockPos` (`PORTING_LOG.md` §"Session 3").
- `IBlockSource` has no `getBlockState` (`PORTING_LOG.md` §"Session 3").
- `ChunkEvent.Load` exists; capabilities/DataFixers do NOT exist in 1.8.9 (`ARCHITECTURE.md` §3).
- TE `shouldRefresh` default is already block-change-only for vanilla TEs (`PORTING_LOG.md` §"Session 2").
- Client `isRemote` `getBlockMetadata()` returns render-stripped meta (TYPE bits removed) (`PORTING_LOG.md` §"Session 6").

### General Forge
- 1.8.9 `EventBus.register(Class)` inspects `java.lang.Class` methods, finds no `@SubscribeEvent`, and silently registers nothing — use instance `@SubscribeEvent` methods (`PORTING_LOG.md` §"Session 9").
- `FMLLaunchHandler.isDeobfuscatedEnvironment` absent → use `Launch.blackboard` flag (`PORTING_LOG.md` §"Session 3").
- `VanillaDoubleChestItemHandler` exists in 1.8.9 Forge (`ARCHITECTURE.md` §3).
- `BlockSourceImpl`/`IBlockSource` and `Block.isEqualTo` exist in 1.8.9 (`ARCHITECTURE.md` §3).
- `ModelLoader.setCustomStateMapper` exists in 1.8.9 (`ARCHITECTURE.md` §3).
- FML `JavaAdapter` requires a public `@Mod` constructor (`PORTING_LOG.md` §"Session 4").

### Version-Specific (SRG / mapping deltas)
- `onBlockAdded` = `func_176213_c` in 1.8.9, DIFFERS from 1.12.2's `func_180633_a` (`docs/PORT_STATUS.md` §"Implementation status"; `PORTING_LOG.md` §"Session 3").
- `isBlocked` = `func_176457_m` (`PORT_STATUS.md` §"Implementation status"; `PORTING_LOG.md` §"Session 3").
- `TileEntity.field_145847_g` is the raw `blockMetadata` field; needs AT (`PORTING_LOG.md` §"Session 6").
- `WorldEvent` exposes a `world` field, no `getWorld()` (`PORTING_LOG.md` §"Session 3").
- `IChunkProvider.getLoadedChunk` absent → `ChunkProviderServer chunkExists + provideChunk` (`PORTING_LOG.md` §"Session 3").
- `TileEntity.setNeighbor` has no MCP name in either environment (`PORTING_LOG.md` §"Session 3").

### Mod-Specific
- Type-aware merge uses a `ChestType` blockstate with meta `facing | type<<2` (`ARCHITECTURE.md` §1).
- `IChestMatchable` default = `Block.isEqualTo`; generic `BlockChest` subclasses inherit the vanilla transformer (`ARCHITECTURE.md` §1; `PORTING_LOG.md` §"Session 1").
- `isChestAt` must ALSO keep the `chestType` (normal/trapped) equality check (`ARCHITECTURE.md` §3).
- Per-mod ASM in the original: Atum ×5, Quark ×3, Lootr, CarryOn — no 1.8.9 targets (`PORTING_LOG.md` §"Session 1"; `KNOWN_ISSUES.md` item 3).

## M. Repeated Mistakes
- Self-inflicted private `@Mod` constructor crash (`PORTING_LOG.md` §"Session 4": "ours was `private` (self-inflicted, not a port issue)").
- Self-inflicted duplicated mod-class body (`PORTING_LOG.md` §"Session 3": "one self-inflicted duplicated mod-class body (rewrote file clean)").
- Migration bug requiring repeated fix loops: Session 8 fix then Session 9 root-cause ("the fixer had in fact never executed at all due to the registration bug") — debugging layered on a false premise (`PORTING_LOG.md` §"Session 8" note, §"Session 9").
- Contaminated test fixtures caused misleading results across Sessions 8–10 (`PORTING_LOG.md` §"Session 10").

## N. Repeated Solutions
- 1.8.9-idiomatic event registration (public constructor + instance `@SubscribeEvent` + `register(new ...)`) applied to `ChestMigrationHandler` (`PORTING_LOG.md` §"Session 9").
- "No code change" fidelity decisions repeated: pairing delay (§"Session 7") and contaminated fixture (§"Session 10").
- Rebuild-and-redeploy to `1.8.9(9)` loop across Sessions 4, 6, 8, 9 (`PORTING_LOG.md`).
- SRG verification via `javap` against the 1.8.9 SRG jar (`PORTING_LOG.md` §"Session 3"; `PORT_STATUS.md` §"Implementation status").
- Backup-world + controlled retest recipe reused for migration verification (`PORTING_LOG.md` §"Session 9", §"Session 10").

## O. Unverified Assumptions
- `docs/ARCHITECTURE.md` §4 is labeled "Why ASM is still required — INFERRED (strong)" — not proven.
- `docs/PORTING_LOG.md` §"Session 9": "pre-mod mutual garbage proven impossible, so garbage is always repaired, legit pairs never stolen" — stated as proven within the log, but the geometric proof is not reproduced and no independent verification is shown.
- `docs/PORTING_LOG.md` §"Session 10": "Singles with no adjacent chest provably cannot rotate." — assertion, no external evidence.
- `docs/PORTING_LOG.md` §"Session 10": contamination conclusion rests on screenshots the user provided; "no fixer can distinguish them" is an argument, not a test.
- Migration residual risks are acknowledged as unverified edge cases (`docs/KNOWN_ISSUES.md` item 7).
- The `PORT_STATUS.md` §"Build status" statements ("Manifest verified... classes + META-INF AT verified") are inspection claims, not runtime-validated.



################ FILE: brainstorming.md ################
## F. Known Bugs / Deviations

### F.1 Registered deviations (registry entries)
- `brainstorming\deviations.toml` (whole file) — every entry is commented out; file header:
  "# The parity harness treats listed ids as expected; anything not listed must match vanilla."
- `brainstorming\docs\deviations.md`, section `## Entries`:
  "_None yet._ (Seed candidates are listed in `plan.md` §16.5.)"
  ⇒ **No registered deviations exist.** NOT STATED: any implemented deviation.

### F.2 Known residual bugs / coverage gaps (unported behavior)
From `handoff.md` `## Open threads / decisions` and `## Session log` (session 32):
- **`onBlockAdded` not ported.** `handoff.md` `## Open threads`: "`Chunk.setBlockState` ends by calling
  `Block.onBlockAdded`, so vanilla reshapes each placed rail (`BlockRailBase.updateState`… ) and drops an
  unsupported torch (`BlockTorch.checkForDrop` -> `setBlockToAir`)." Session 32: "non-remote
  `onBlockAdded` drops a mineshaft torch the port writes (seed 12345 (-48,-48))".
- **Lava-spring/cascade coverage gap.** `handoff.md` session 22: "a lava spring next to water triggers
  `checkForMixing` (obsidian/cobblestone) whose flag-3 set cascades into neighbouring static lava … that
  fixture (seed -7 chunk (-48,-48)) is excluded". Session 32 restates it.
- **1-block ore-edge diff.** `handoff.md` session 32: "a 1-block ore edge on a few chunks (seed 0/12345
  (512,512), seed -7 (100,-50))."
- **Multi-start / order-dependent structure boxes not replicated.** `handoff.md` `## Open threads`:
  "vanilla's iteration order depends on the map's whole history … it is *not* a function of (seed, chunk)".
- **Coverage gaps explicitly recorded:** `handoff.md` `## Open threads` — `terrain_parity` does not
  exercise `ice` or `red_sandstone`; `caves_parity` misses "ravines writing a top block and caves stripping
  the meta off a mesa floor"; heightmap/skylight arrays "are **not** ported yet".
- **`nextGaussian` / `MathHelper.atan2` deferred.** `handoff.md` `## Open threads`: "`nextGaussian` needs
  Java `StrictMath.log` (fdlibm) via `jmath` … `MathHelper.atan2` (fdlibm tables) is also deferred".

### F.3 Bugs caught & recorded (see G for the fixes)

---

## G. Previously Solved Problems

Harness- or reflection-caught bugs fixed, with citations (`handoff.md` `## Session log`):

- Accumulate-vs-clear noise bug — session 1: "the noise harness caught a real accumulate-vs-clear bug".
- `GenLayerHills.field_151628_d` unseeded top Zooms — session 2; restated `## Open threads`
  "Biome-layer gotcha (verified by reflection)".
- Mesa cache (`Random(0)`), orange-loop `+2`, `ChunkPrimer` x/z transposition — session 7 / `## Done so far`.
- `getHorizontalIndex` order (`SOUTH 0, WEST 1, NORTH 2, EAST 3`) — session 9.
- `Cross`'s never-set `coordBaseMode` — session 9.
- `generateStructure` box `(chunk << 4) + 8` — session 13.
- `getAverageGroundLevel` = `seaLevel + 1` = **64** not 63 — session 24.
- Ocean-monument room offset `(getXWithOffset(9,22), minY, getZWithOffset(9,22))`; entry room must be
  marked `chosen` — session 27.
- `Blocks.stone_stairs` is id **67** not 109 — session 26.
- `BlockSilverfish.EnumType.STONEBRICK` is meta **2** not 0 — session 30.
- Village: fields use still water (id 9), torch meta E=1/W=2/S=3/N=4, white wool meta 15 — session 29.
- `WorldGenCanopyTree` second leaf layer at `top_y + 1`; `WorldGenIceSpike` edge `nextFloat()` must be
  short-circuited — session 23.
- Dungeon empty Rust range `(3..=-1).rev()` never ran → fixed to `(-1..=3).rev()` — session 32.
- `f64::sin` mis-reduction exactly at `PI` (`SIN_TABLE[32768]`) — session 32; `jmath` pins the entry.
- `enchantment` `canApplyTogether` asymmetry (silk touch ↔ fortune) — session 12.

---

## K. Reusable Technical Knowledge

All findings below are **as documented by this project about vanilla 1.8.9** (or about Horizon), not
independently verified by this audit.

### K.1 General Minecraft 1.8.9 / version-specific quirks (most reusable)
- **Exact RNG order is the spec.** `plan.md` §7: "`java.util.Random` LCG + rejection sampling"; `AGENTS.md`:
  "Vanilla 1.8.9 is the specification, down to the order of random calls."
- **`java.util.HashMap` iteration order is a live parity dependency** — spread hash, doubling resize,
  `treeifyBin` early resize (9th colliding key), `Integer`/`Long` hash codes. `handoff.md` `## Open threads`
  "Java `HashMap` iteration order is a live parity dependency."
- **Biome-cache index transposition.** Caves/ravines read biomes at `x + z*16` while the surface pass reads
  `z + x*16`. `handoff.md` `## Done so far (parity + perf)`.
- **Cave vs ravine liquid/meta differences.** Caves fill below y=11 with `Blocks.lava` (id 11), ravines with
  `Blocks.flowing_lava` (id 10); caves strip meta off the replaced floor, ravines keep it. `handoff.md`
  `## Done so far`.
- **Height map = `1 +` highest block with `getLightOpacity() != 0`** (water/ice count; lava/snow layers do
  not). `handoff.md` `## Open threads` "Height map / biome array notes".
- **Biome array is a linear (non-transposed) copy of generation biome ids**, `(byte) biomeID`, index `x + z*16`.
  `handoff.md` session 8.
- **Structure registration writes no blocks; `populate` writes them on a different RNG stream.**
  `handoff.md` `## Open threads` "Structure phases (important)".
- **`generateStructure` box is `(chunk << 4) + 8`.** `handoff.md` session 13.
- **`WorldProvider.getAverageGroundLevel()` = `seaLevel + 1` = 64.** `handoff.md` session 24.
- **`EnumFacing.getHorizontalIndex()` order is `SOUTH 0, WEST 1, NORTH 2, EAST 3`.** `handoff.md` session 9.
- **`MapGenScatteredFeature` grid seed `14357617`; monument `10387313`; village `10387312`; stronghold ring
  `(1.25*spread + nextDouble())*32*spread` at 120°.** `handoff.md` `## Open threads` (structures).
- **Grid-placement seeds and biome gates** for scattered feature, monument, village (`handoff.md`).
- **Water/lava springs one-step tick semantics; static-liquid flag-3 neighbour conversion.**
  `handoff.md` session 22 / `## Open threads` "Springs".
- **Freeze/snow pass incl. `getFloatTemperature` altitude/temperature-noise correction.** `handoff.md` session 32.
- **`WorldGenLakes`, `WorldGenDungeons`, `SpawnerAnimals.performWorldGenSpawning` skipped (entities only).**
  `handoff.md` session 32.
- **Mesa cache: `BiomeGenMesa` caches per-world noise from `Random(0)` on a fresh JVM; one seed per JVM.**
  `handoff.md` `## Open threads` "Mesa cache quirk".
- **`MathHelper.SIN_TABLE` is fdlibm; Rust `f64::sin` differs at `sin(PI)` (index 32768).**
  `handoff.md` session 32.
- **`Chunk.setBlockState` calls `Block.onBlockAdded`** → rail reshaping/torch drop (`handoff.md` `## Open threads`).
- **Block id/meta traps (documented):** `stone_stairs`=67; `BlockSilverfish.STONEBRICK` meta=2; white wool
  meta=15; torch meta E=1/W=2/S=3/N=4; fields use still water id 9; orange `~ORANGE & 15`=1, blue=11;
  sandstone `DEFAULT/CHISELED/SMOOTH`=0/1/2; stair default meta 3 (`handoff.md` sessions 25–30).
- **`BlockLeaves`/`BlockLog.breakBlock` flag nearby leaves `CHECK_DECAY` (meta bit 8).**
  `handoff.md` session 21 / `## Open threads` "`breakBlock`".
- **Mineshaft corridor chests roll enchantment RNG via `Items.enchanted_book.getRandom` →
  `buildEnchantmentList` → `mapEnchantmentData`.** `handoff.md` session 10.
- **`EnchantmentHelper.buildEnchantmentList` fills in id order but reads in HashMap order; `canApplyTogether`
  is asymmetric.** `handoff.md` session 12 / `## Open threads`.
- **Villages require `StructureStart::sizeable` (>2 non-road pieces); `RightTurn` weight produces a
  `LeftTurn` (SHRT never produced).** `handoff.md` sessions 17/18.
- **Nether fortress `hellRNG` is shared across chunks (not fresh per chunk).** `handoff.md` `## Open threads`.

### K.2 General Forge (if any)
- Only the **oracle driver mod** uses Forge: "Forge 1.8.9 MDK … for the oracle driver mod" (`plan.md` §15).
- The secondary source tree is "**Forge-patched** (978 / 1,641 files reference `net.minecraftforge`)",
  and the rule is: "**port the vanilla branch**; ignore `net.minecraftforge.*` hooks" (`plan.md` §6.1).
  ⇒ Reusable general-Forge knowledge (API/registration/events): NOT STATED in these docs.

### K.3 Engine / infrastructure (Horizon, version-agnostic)
- Reusable design/architecture (not code): culling, arenas, `SharedFrames`, thread pools, `io_pool`,
  streaming/pregeneration, wgpu device layer — `docs\horizon-performance-reuse.md` §§1–7.
- Reuse is **not yet realized**: "We copy **no Horizon runtime code today**"
  (`docs\horizon-performance-reuse.md` §"Current reality"). Proposed, not verified.
- Horizon's own headline numbers: "3.5x start, 38% over Sodium, 47.8 ms/tick @ 50 bots"
  (`docs\horizon-performance-reuse.md` §"Current reality").

### K.4 Reusable for a mod-porting framework
- Inputs + mapping choice align with the 1.8.9 modding ecosystem: MCP `stable_22` ("matches the 1.8.9
  modding ecosystem", `plan.md` §13).
- The decompile pipeline is documented: "`joined.srg` + `stable_22` CSVs → `joined-mcp.srg` →
  SpecialSource remap → Vineflower decompile" (`plan.md` §15 Notes).
- Secondary source-tree caveats: Forge-patched, partially mapped (376 `func_`, 292 `field_`), not buildable
  (`plan.md` §6.1) — a reusable warning for any porting effort using Forge-patched sources.
- The per-harness quirks list (K.1) is directly reusable as a checklist of behavioral traps.

---

## M. Repeated Mistakes

Patterns (each instance cited); no defect is asserted beyond what the docs state.

- **Wrong block id / metadata constants (repeated).** `stone_stairs` 67 vs 109 (`handoff.md` session 26);
  monster-egg meta 2 vs 0 (session 30); white wool meta 15, torch meta mapping (session 29);
  orange/blue clay meta (session 25). Class of error: transcribing ids/meta instead of dumping them.
- **RNG draw order / eager evaluation.** `WorldGenIceSpike` edge `nextFloat()` must be short-circuited
  (`handoff.md` session 23); `WorldGenCanopyTree` leaf layer off-by-one (same session).
- **Off-by-one in ground level.** `seaLevel + 1` = 64 not 63 (`handoff.md` session 24).
- **Rust range semantics.** `(3..=-1).rev()` empty range (session 32).
- **Transposed/incorrect array indexing.** Biome-cache `x + z*16` vs `z + x*16` (`handoff.md` `## Done so far`).
- **Library-function divergence assumed exact.** `f64::sin` at `PI` (session 32); fdlibm `Math.cos/sin`
  vs Rust in stronghold ring (`handoff.md` `## Open threads` "Strongholds" caveat).
- **Map/iteration-order dependence.** `structureMap` HashMap order (sessions 9/10); enchantment map order
  (session 11) — both recur as a class of problem tied to Java `HashMap`.

---

## N. Repeated Solutions

- **Harness plus first-differing-coordinate reporting** consistently catches bugs (`plan.md` §6.3;
  `handoff.md` sessions 12, 24, 25, 26, 27, 32, etc.).
- **Dump tables from the live game** (`BlockTableOracle`, `MaterialTableOracle`, `BiomeDecorTableOracle`)
  rather than transcribing (`handoff.md` sessions 8, 19, 20).
- **Reflection to read real engine state** (`SIN_TABLE`, biome layer, effective decorator)
  (`handoff.md` sessions 2, 20, 23, 32).
- **Guarded-mirror oracle isolated by mode** for entangled RNG draws (`handoff.md` session 19 and
  `## Open threads` "Decoration (1e/1f)").
- **Single-start-per-box corpora + forward==reverse guard** for HashMap-order dependence
  (`handoff.md` sessions 13, 18, 24).
- **One seed per JVM** for Mesa per-world cache (`handoff.md` `## Open threads` "Mesa cache quirk").
- **Throwaway `*Scan.java` scripts** in gitignored `.local\` to find fixtures
  (`handoff.md` sessions 14–18, 23).
- **`javap`/bytecode as truth when mapped names are ambiguous** (`plan.md` §6.1; session 13).
- **Cache oracle + probe outputs** to keep the agent loop fast (`handoff.md` sessions 31/31b/31c).

---

## O. Unverified Assumptions

Stated as assumptions/proposals in the docs; not verified by this audit.

- **Vulkan/wgpu swap is player-invisible** because "pixels are gated by the render harness" — but no
  render harness exists (`plan.md` §13; `docs\ARCHITECTURE.md`). Asserted, not demonstrated.
- **Rust `f64::cos/sin` exact for the stronghold corpus** — "a 1-ULP difference could only flip a `round`
  at an exact `.5` boundary" (`handoff.md` `## Open threads` "Strongholds").
- **`treeifyBin` actual treeification deliberately not modelled** (`handoff.md` `## Open threads`
  "Java `HashMap` iteration order"): parity relies on no bin reaching 8 in the modelled maps.
- **Mesa `Random(0)` model** matches vanilla by running one seed per JVM (`handoff.md` `## Open threads`).
- **Performance baselines caveated** — Rust base-terrain-only vs Java `provideChunk`
  (`docs\performance-baselines.md` §"Base terrain, per chunk — 2026-11-21").
- **Relative performance targets** ("≥ 3× vanilla FPS", "memory ≤ 50%") are targets, not measured
  (`plan.md` §13; `docs\performance-contract.md` §3, many `TBD`).
- **"1.8.9 is a lighter game than 26.3"** — stated as an honest caveat, not measured here
  (`plan.md` §13; `docs\horizon-performance-reuse.md` §"Honest caveats").
- **Horizon methods are the right architecture for 1.8.9** — a design bet (`plan.md` §9; PHILOSOPHY).
- **All inputs verified by hash** — docs claim it (`README.md` §Status; `plan.md` §15), not checked here.

---



################ FILE: buildcraft.md ################
## F. Known Bugs

Documented defects fall into three groups: (1) port defects that were fixed,
(2) deliberately preserved source bugs, (3) known residual issues.

1. **Preserved source bugs** (deliberate, do not "fix"):
   - `RedstonePowerProvider.writeToNBT` calls `super.readFromNBT` —
     `API_DELTA.md` "Slice 2 behavioral notes" note 2.
   - `ClassMapping` second loop iterates `unsignedByteFields` instead of
     `unsignedByteArrayFields` — `API_DELTA.md` "Slice 4 behavioral notes" note 4.
   - `EntityLaser.readEntityFromNBT` swaps `headY`/`headZ` and `tailY`/`tailZ` —
     `ASSUMPTIONS.md` A25; `API_DELTA.md` "Slice 5 behavioral notes" note 1.
   - `EntityPowerLaser` empty initial data-watcher value — `API_DELTA.md`
     "Slice 7 behavioral notes" note 9.
   - `PipeTransportLiquids.PipeSection.writeToNBT` reads `in[...]` back instead
     of writing it — `API_DELTA.md` "Slice 9c behavioral notes" note 5 (row 788).
   - `PipeRenderState.clean()` does not clean `plugMatrix` — `API_DELTA.md`
     "Slice 9f behavioral notes" note 2.
   - `RenderLaser.doRender` calls `entity.setAngles(45, 180)` after drawing —
     `API_DELTA.md` "Slice 6 behavioral notes" note 4.
   - `PipePowerWood.getIconIndex` solid sprite quirk — `SLICE9D...` "Behavior
     notes" note 10.
   - `PipeItemsClay.getIconIndex` returns `PipeLiquidsClay` sprite —
     `FEATURE_LEDGER.md` "Slice 9b" (row 364).
2. **Port defects found and fixed** (representative; full list in `STATE.md`
   "Gate Status"):
   - Inherited-Minecraft-method `NoSuchMethodError` (`ItemBuildCraft.setCreativeTab`)
     — `evidence/client_crash_analysis.txt`; rule in `API_DELTA.md`
     "Reobfuscation Constraint".
   - Model JSON with both `parent` and `elements` (rejected) and missing
     `display` — slice 7/10/12 fixes.
   - 64x32 model sheets rejected by the block atlas — `SLICE7...` "13.1 Client-Defect Fix 1".
   - Piston state not synced (package-private fields) — same section.
   - `TilePump` using `getWorldTime()` instead of `getTotalWorldTime()` —
     `evidence/slice8b_client_fixes.txt` FIX 3.
   - Shared `FluidRenderer` +Z/+X faces wound inward (back-face culled) —
     `SLICE8C_REFINERY_WORKING.md` "Client fix 1 - fluid sides".
   - Pipe flicker / ghost arm / drop drift — `API_DELTA.md` "Slice 9a behavioral notes".
   - Pipe running/hit particle crash (null `EntityDiggingFX` source position) —
     `SLICE9D...` "Client result".
   - Gate item raw-key names — `evidence/slice9e_gate_wire_smoke_summary.txt` "Client fix 1".
   - Silicon model JSON UTF-8 BOM + laser lighting leak — `evidence/slice10_closure.txt`.
   - Builders marker comma-decimal JSON + missing `uv` + 7.2 migration —
     `evidence/slice11_closure.txt`.
   - Factory blockstate double `block/`, missing `display`, facing state mapper,
     frame/chute model chain — `STATE.md` "Handoff Snapshot" and
     `evidence/slice12_*`.
3. **Known residual issues:**
   - FML binary-patch ERROR lines in the dev log are "harmless and unrelated to
     the mod" (`FINAL_REPORT.md` "8. Known issues").
   - Client visuals rely on user reports (`FINAL_REPORT.md` "8. Known issues").
   - Slice 9d power overload state "was not exercised server-side"
     (`SLICE9D...` "Implementation result").
   - Slice 14 drop filter delta (above).

---

## G. Previously Solved Problems

(Selected; each cites file + heading.)

- **Reobfuscation of inherited Minecraft calls** — call through `super` or an
  MC-typed reference; verify every jar with `javap`. `API_DELTA.md`
  "Reobfuscation Constraint (found in slice 1 client test)".
- **1.5.2 vs 1.8.9 wrench rotation semantics** — `ItemWrench.canRotate` restores
  1.5.2's vanilla set. `API_DELTA.md` "Wrench rotation default".
- **Oil/water displacement and side-face culling** —
  `BlockOilStill.canDisplace/canFlowInto/displaceIfPossible/shouldSideBeRendered`.
  `API_DELTA.md` "Behavioral Adaptations" item 6.
- **Numeric id collisions / biome id collisions** — registry names; oil biome
  defaults relocated 160/161 → 126/127 with write-back. `API_DELTA.md`
  "Behavioral Adaptations" items 3, 8.
- **Item display names via BuildCraft `Localization`** — `ItemBlockBuildCraft` /
  `getItemStackDisplayName`. `evidence/slice8b_client_fixes.txt` FIX 1.
- **1.8.9 time-source split** — `SafeTimeTracker`, pump scan, and
  `PipeTransportPower.step()` all migrated to `getTotalWorldTime()`
  (`SLICE8B...`; `SLICE9D...`).
- **Client-only method stripped from server** — `IBlockAccess.getCombinedLight`
  routed via `CoreProxy.getPackedLight`. `evidence/slice8b_client_fixes.txt`
  FIX 4.
- **Blockstate/state-mapper not forwarding a property** — quarry/mining-well
  `facing`. `evidence/slice12_frame_pipe_style_summary.txt` §1.
- **Static pipe geometry** — ISBRH replaced by a baked `ISmartBlockModel`
  (`PipeModel`) + unlisted `PipeData` property. `SLICE9_TRANSPORT_INVESTIGATION.md`
  "Rendering"; `API_DELTA.md` notes.
- **7.2 fluid/tank/refinery renderer migrations** (`PipeRendererFluids`,
  `RenderTank`, `RenderRefinery`). `SLICE9C...` "7.2 fluid renderer migration";
  `SLICE8C_REFINERY_WORKING.md`.
- **Frame/chute rendering** — 1.5.2 renderer re-ported: `FrameModel`
  (baked) + `RenderHopper`/`ModelFrustum` (TESR). `SLICE12_frame_pipe_style_summary.txt`
  and `HANDOFF.md` "Sixth client pass / chute fix #5".

---

## K. Reusable Technical Knowledge

### K.1 General Minecraft 1.8.9

- No custom block render types: `ISimpleBlockRenderingHandler`/`getRenderType()`
  are gone; static geometry must be baked models or TESRs.
  `SLICE9_TRANSPORT_INVESTIGATION.md` "1.8.9 API realities" item 3.
- The block atlas rejects non-square, non-animated textures ("broken aspect
  ratio and not an animation"); 64x32 sheets were rescaled to 64x64.
  `SLICE7...` "13.1 Client-Defect Fix 1".
- A model may not declare both `parent` and `elements` (`BlockModel requires
  either elements or parent, found both`); a model with no `display` gets the
  identity transform. `API_DELTA.md` slice 7 note 10; `STATE.md` "Handoff Snapshot".
- `getWorldTime()` is time-of-day; `getTotalWorldTime()` is monotonic.
  `evidence/slice8b_client_fixes.txt` FIX 3.
- `IBlockAccess.getCombinedLight` is `@SideOnly(CLIENT)` and stripped from the
  dedicated server. `evidence/slice8b_client_fixes.txt` FIX 4.
- `GlStateManager` exposes the `GL11` push/pop/translate/rotate/scale/lighting
  operations. `API_DELTA.md` slice 6.
- Numeric block/item/fluid ids are runtime-assigned and unstable; use registry
  names. `ASSUMPTIONS.md` A4/A20.

### K.2 General Forge

- `SimpleNetworkWrapper`; handlers run off the game thread, so schedule with
  `MinecraftServer.addScheduledTask`/`Minecraft.addScheduledTask`.
  `API_DELTA.md` slice 4.
- `RenderingRegistry.registerEntityRenderingHandler(Class, IRenderFactory)`;
  factories must be registered during client preInit because `RenderManager`
  consumes the map in its constructor. `API_DELTA.md` slice 6.
- Reobfuscation does not remap an inherited Minecraft method when the call-site
  owner is a mod class; call via `super`/MC-typed reference and verify with
  `javap`. `API_DELTA.md` "Reobfuscation Constraint".
- FML dev runs log binary-patch ERROR lines; harmless.
  `FINAL_REPORT.md` "8. Known issues".

### K.3 Version-specific (1.5.2 → 1.8.9 mapping knowledge)

- `ForgeDirection` → `EnumFacing` (ordinal order DOWN, UP, NORTH, SOUTH, WEST,
  EAST is identical). `SLICE9E...` "1.8.9 API adaptations" §1.
- `LiquidStack`/`LiquidTank`/`ITankContainer` → `FluidStack`/`FluidTank`/
  `IFluidHandler`. `SLICE9C...` mapping table.
- `@NetworkMod`/`Packet250CustomPayload` → `SimpleNetworkWrapper`/netty.
  `API_DELTA.md` slice 4.
- `Icon`/`IconRegister` → `TextureAtlasSprite`/`TextureMap`; one stitched atlas.
  `API_DELTA.md` slice 6.
- `getItemDisplayName` → `getItemStackDisplayName`; `getInvName` → `getName`;
  `isStackValidForSlot` → `isItemValidForSlot`; `getStackInSlotOnClosing` →
  `removeStackFromSlot`. `API_DELTA.md` slice 1/slice 12 tables.
- `Block.rotateBlock` 1.8.9 default cycles any `facing`/`rotation` property,
  unlike 1.5.2's `RotationHelper`. `API_DELTA.md` "Wrench rotation default".
- Module-prefixed registry names (`buildcraft|energy:engineBlock`) vs clean
  asset domain (`buildcraft:...`) require a client `IStateMapper`.
  `API_DELTA.md` slice 7 note 1/note 14.
- Item/block sprites stitch into one atlas; the source item/block map split is
  collapsed. `ASSUMPTIONS.md` A27.
- `ItemStack(damage)`-based icons are replaced by metadata item models.
  `SLICE9E...` "1.8.9 API adaptations" §8.

### K.4 Mod-specific (BuildCraft)

- 1.5.2 is the behavioural authority; 1.8.9 vanilla/Forge is the API authority.
  `ASSUMPTIONS.md` A2.
- The source's `power.framework` config is read but `forcePneumaticPower=true`
  always selects `PneumaticPowerFramework`. `FINAL_REPORT.md` deviation 12.
- BuildCraft keeps its own `lang/buildcraft/en_US.properties` via
  `Localization`; block items need `ItemBlockBuildCraft` for display names.
  `evidence/slice8b_client_fixes.txt` FIX 1.
- Source engine naming quirk: Stirling GUI title vs item "Steam Engine".
  `FINAL_REPORT.md` deviation 11.
- `TileFiller extends factory.TileMachine` forces the Builders→Factory dep.
  `FINAL_REPORT.md` deviation 9.
- Dead consumer content (Builder/Architect/Blueprint Library/Blueprint item) is
  unobtainable in 1.5.2 (commented-out creative tabs/recipes/`TileBuilder`
  building). `evidence/slice9gh_closure.txt`.
- Source build README claims Java 11 (`BuildCraft-1.5.2\README.md`), while the
  port toolchain uses JDK 8 (`STATE.md` "Environment") — see Q.

---

## M. Repeated Mistakes

- **Model JSON invalid combinations** (both `parent` and `elements`, `"elements":
  []`, missing `display`, missing `uv`, `block/block` parent, BOM, comma
  decimals) recurred across slices 7, 9f, 10, 11, 12.
  (`SLICE7...` 13.1; `STATE.md` slice 12 passes;
  `evidence/slice10_closure.txt`; `evidence/slice11_closure.txt`;
  `TEST_MATRIX.md` S12-F4.)
- **64x32 texture atlas rejection** hit engines (slice 7) and the hopper sheets
  (slice 12). (`SLICE7...` 13.1; `HANDOFF.md` "Fifth client pass".)
- **Using `getWorldTime()` where total time is meant** hit `SafeTimeTracker`, the
  pump scan, and `PipeTransportPower.step()`.
  (`SLICE8B...`; `SLICE9D...`.)
- **Calling a client-only method from common/server code** — `getCombinedLight`
  (`evidence/slice8b_client_fixes.txt` FIX 4).
- **State mapper not forwarding a property** — engine, then quarry/mining well
  (`API_DELTA.md` slice 7 note 1; `evidence/slice12_frame_pipe_style_summary.txt` §1).
- **Raw localization keys shown** for block items / gate / chipset / plug
  (`evidence/slice8b_client_fixes.txt`; `slice9e...`; `slice10_closure.txt`).
- **Risk of "fixing" preserved source bugs** — repeatedly warned
  (`ASSUMPTIONS.md` A23/A25; `API_DELTA.md` slice 4 note 4).

---

## N. Repeated Solutions

- **Asset regeneration with invariant culture and BOM-free output**
  (`evidence/slice11_closure.txt`; `evidence/slice10_closure.txt`).
- **Nearest-neighbour row duplication of 64x32 sheets to 64x64** so existing UVs
  remain valid (`SLICE7...` 13.1; `HANDOFF.md` "Fifth client pass").
- **Add explicit `display` transforms** copied from the vanilla `block/block`
  model (`SLICE7...`; `evidence/slice8b_client_fixes.txt` FIX 2).
- **Add `tile.<block>.name` lang keys and use `ItemBlockBuildCraft` /
  `getItemStackDisplayName` overrides** for display names.
- **1.8.9 `IStateMapper` to the clean `buildcraft` domain** for module-prefixed
  registry names (engines, tank, pump, refinery, laser, silicon, quarry).
- **Re-verify with `javap` after every `reobfJar`**; call inherited MC methods
  through `super`/MC-typed references.
- **Boundary + behaviour server smokes** before client test.
- **Route client-only APIs through the proxy** (`CoreProxy.getPackedLight`).

---

## O. Unverified Assumptions

Beyond H.1, the following are stated as assumptions or unverifiable-by-doc:

- `ASSUMPTIONS.md` A2 "No API is guessed" is a policy claim; this audit did not
  cross-check every mapping against the Forge sources.
- `ASSUMPTIONS.md` A5 camel-case registry-name acceptance rests on a DartCraft
  precedent, not a port test.
- `ASSUMPTIONS.md` A16: "A failed client-side check cannot be distinguished from
  an untested feature; the ledger remains `UNVERIFIED` until the user reports."
- Client-visual correctness is asserted only via user reports; no automated
  client run exists (`FINAL_REPORT.md` "8. Known issues").
- Slice 9d overload visuals were "part of the client check" and "not separately
  called out" (`SLICE9D...` "Client result").
- Legacy fluid NBT read via `FluidRegistry.getFluid(id)` is documented as "a best
  effort"/approximation (`SLICE7...` risk 4; `SLICE7...` outcome).
- `API_DELTA.md` "End of slice 9a report" / `SLICE9A` note 1: item drift was the
  subject of seven fix attempts before resolution (`STATE.md` "Gate Status").
- Tank/pump/quarry/auto-workbench keep 1.5.2 legacy read paths "so a world saved
  by an earlier pass ... still loads" (`evidence/phase8_audit.txt` §4) — not
  tested against a pre-port 1.5.2 world.

---



################ FILE: dartcraft.md ################
## F. Known Bugs / Known Issues (quote + path + heading)

From `DartCraft-1.8.9/docs/KNOWN_ISSUES.md` — § "## Open":

- "7. (?) Shimmer ~95%: user verdict "not exact 100% like 1.5.2, but good enough". Suspected residual: lighting/normalization (port divides gold by 255; 1.5.2 fed raw 0-255 floats into GL clamping). Documented, may chase later, may not. Owner: M09".
- "3. (VERIFIED) Chest-box render chain — user PASS "everything now look good" 2026-09-20 ...".
- "4. (?) NEI overlays ... have no 1.8.9 target yet — JEI vs drop decision. Owner: M12".
- "5. (!) Force pipe backend — DECIDED 2026-09-28 (`M11_FEASIBILITY.md`): DEFER, no code. ... M12 prerequisite: a BC7 1.8.9 API jar, then port-behind-BC."
- "6. (PARTIAL) Power APIs. **BuildCraft MJ DONE 2026-12-03 (jar `60B635D7`)** ... Still open under #6: IC2 EU ... a rewrite, since `ic2.api.item.Items` is gone in 1.8.9 IC2; `IVisRepairable`/`IToolGrafter`/Thaum `doRepair` (Thaumcraft/Forestry absent). Owner: M12."
- "8. (?) Machine render fidelity (U1 polish, 2026-10-04; engine reworked 2026-11-30) — engine now uses a TESR ... The infuser/frame remain static baked multi-element models. Infuser missing: floating tome (`ModelBook`), translucent glass, FACING-side orientation ... Owner: M08 polish / M12 audit."
- "9. (VERIFIED, not a 1.5.2 bug — re-opened 2026-11-30, QoL deviation applied) Infuser "small push" when standing next to it. ... FIX: full-cell footprint `0,0,0 → 1,0.7,0.9`..." [sic: text says `0,0,0 → 1,0.7,1`; the closing brace in the source is `1`].

From `DartCraft-1.8.9/docs/PORTING_STATUS.md` — § "## Known problems / blockers":

- "KNOWN_ISSUES #7 (shimmer ~95%, user-accepted), #4 (NEI→M12), #6 (power APIs→M12) still open."

From `DartCraft-1.8.9/docs/TESTING.md` — § "### M08 machine render cycle":

- "- [ ] ENGINE final look ...", "- [ ] INFUSER final look ...", "- [ ] GUI tabs ..." (unchecked retest items).

No bug-IDs are used beyond KNOWN_ISSUES `C#` / `#n` and DEVIATIONS `#n`.

---

## G. Previously Solved Problems (quote + path + heading)

From `DartCraft-1.8.9/docs/KNOWN_ISSUES.md` — § "## Closed":

- "C1) TileBox contents lost on round-trip — VERIFIED fixed (ghost-purge + `updateContainingBlockInfo`), user PASS Survival-only."
- "C2) TileBox wrong-face-until-rejoin (1.5.2 flaw) — fixed by design (facing recomputed, flag 3, `markBlockForUpdate`)."
- "C3) Box instant-inventory at close range — tuned to vanilla 10 ticks, user-confirmed final."
- "C4) Item models missing (missingno + oversized held cube) — VERIFIED fixed (binds moved preInit; tool grip pose). User PASS."
- "C5) Magic sound silent — VERIFIED fixed (sound categories `block/player/hostile`; whole-file rejection was the cause). User PASS."
- "C6) Wrenched chests formed triple/row chests — VERIFIED fixed (`canPlaceBlockAt` guard, 1.5.2 parity ...). User PASS."
- "C7) Chest-box held in third-person huge/flipped ... — VERIFIED fixed (`LayerHeldTileBox` ...). User PASS."
- "C8) Wrenched ender chest dismantle drop missingno — VERIFIED fixed (dismantle dropped facing meta 2-5 ...; now meta 0). User PASS."
- "C9) Stairs dark tops — FIXED by the 2026-09-27 vanilla rewrite (user screenshot: lit tops)."
- "C10) Old-world slab/stairs orphaned by the rewrite (registry rename) — accepted, test world only, no migration."
- "C11) Engine GUI `Null fluid supplied to fluidstack` spam — FIXED 2026-11-30".
- "C12) Engine/infuser held huge + rotated in third person — FIXED 2026-11-30".
- "C13) Engine/infuser GUI "out of place writings" — FIXED 2026-11-30 ... Updated 2026-12-03: user rejected the self-contained `GuiTab`; tabs are now the REAL Thermal Expansion 1.8.9 CoFH tab framework".
- "C14) Engine always sideways after placement — FIXED 2026-11-30".
- "C15) Wrenching engine/infuser dropped a missingno box — FIXED 2026-11-30".

From `DartCraft-1.8.9/docs/PORTING_LOG.md`:

- § "2026-09-20 — ghost-tile hunt": "Root cause fixed: purge auto-created empty tile (`removeTileEntity` after `setBlockState`, before install) + `updateContainingBlockInfo()`."
- § "2026-09-28 - M06 recipe crash fix": "Fix: both inertCore variants via ShapedOreRecipe".
- § "2026-12-03 - M12 Phase B: BuildCraft MJ power": "Crash found + fixed by the smoke: the first no-BC run threw `NoClassDefFoundError: TileForceEngineBC` ... Fixed by moving every BC tile reference into `BCCompatTiles`".

---

## K. Reusable Technical Knowledge (each cited)

### General Minecraft 1.8.9
- `BlockContainer.getRenderType()` returns **-1** by default; blocks extending `BlockContainer` must override to 3 or render invisible — `PORTING_STATUS.md` § "Key discoveries".
- The stitcher rejects non-square textures without animation mcmeta: "`Problem: broken aspect ratio and not an animation`" — `PORTING_STATUS.md` § "Key discoveries"; `M08_FEASIBILITY.md` § "3"/"cd UPDATE 2026-10-04".
- `ModelLoader` bakes preInit→init; binds must be in preInit — `SOURCE_MAP.md` § "M02"; `PORTING_LOG.md` § "2026-09-20 — M02 B1+B2".
- Vanilla `RenderItem` hardcodes bow-pull models for the vanilla bow only (identity check) — `PORTING_STATUS.md` § "Key discoveries"; `TESTING.md` § "M06".
- `setBlockBounds` has no state param — `PORTING_STATUS.md` § "Key discoveries".
- `IRecipe.getRemainingItems` required on 1.8.9 — `PORTING_LOG.md` § "2026-09-20 — M04 Phase B implement".
- `MovingObjectPosition.getBlockPos()`, `Chunk.getWorld()`, `S35PacketUpdateTileEntity` — `PORTING_LOG.md` § "2026-09-20 — M05 Phase B2 implement".
- `ITileEntityProvider` required for TE creation — `PORTING_LOG.md` § "2026-09-20 — M05 Phase B2 implement".
- Name changes proven by compiler/jar: `isBlockSolid`, `crafters`+`onCraftGuiOpened`, `ITickable.update`, `canUpdate` gone, `getMaxStackSize` on `ItemStack`, `GuiTextField(int,FontRenderer,...)`, `addItemStackToInventory` returns boolean, `getEntitiesWithinAABB` returns `List<Entity>`, `PotionEffect(int,int,int,boolean,boolean)`, `rayTraceBlocks` 5-arg, `MONSTER`, `Block.soundTypeWood`, `sendToDimension(msg,dimId)`, `mouseClicked` throws IOException, `renderToolTip` split, `ENCHANT` stable — `PORTING_STATUS.md` § "Key discoveries".
- `TextureStitchEvent.Pre` icon registration (TE `ProxyClient.registerIcons` pattern) — `DEVIATIONS.md` #22.

### General Forge
- `registerTESRItemStack` passes null TE + no stack (dead for per-stack renders) — `SOURCE_MAP.md` § "M02"; `DEVIATIONS.md` #2/#11.
- `SimpleNetworkWrapper.registerMessage(handler,msg,disc,Side)`; discriminators are global per channel — `M03_FEASIBILITY.md` § "2. 1.8.9 API".
- Handlers run on the Netty thread; schedule via `Minecraft.addScheduledTask` / `MinecraftServer.addScheduledTask` — `M03_FEASIBILITY.md` § "2".
- `ByteBufUtils.read/writeUTF8String|writeItemStack|writeTag` replace manual NBT framing — `M03_FEASIBILITY.md` § "2".
- `OreDictionary.getOres` returns empty when absent (safe unconditional hooks) — `M12_FEASIBILITY.md` § "4" item 5.
- `EnumHelper.addToolMaterial(String,int,int,float,float,int)`, `EnumHelper.addArmorMaterial(String,int,int[],int)` — `M06_FEASIBILITY.md` § "2"; `M07_FEASIBILITY.md` § "2".
- `Item.setHarvestLevel` + `ItemTool` auto-class replace `MinecraftForge.setToolClass` — `M06_FEASIBILITY.md` § "2".
- `Item.getArmorTexture(ItemStack,Entity,int,String)` called via `ForgeHooksClient` — `PORTING_STATUS.md` § "Key discoveries"; `M07_FEASIBILITY.md` § "2".
- `ITickHandler/ITickType` gone → `ClientTickEvent`/`ServerTickEvent`/`RenderWorldLastEvent` — `M07_FEASIBILITY.md` § "2".

### Version-specific (1.5.2 → 1.8.9)
- `LiquidStack/LiquidTank/ITankContainer/LiquidContainerRegistry` gone → Fluids — `M04_FEASIBILITY.md` § "3"; `M08_FEASIBILITY.md` § "2".
- Numeric block/item IDs gone → registry names — `M04_FEASIBILITY.md` § "3".
- Capability fields: `75100_b`=isFlying / `75101_c`=allowFlying (inverted from memory) — `PORTING_STATUS.md` § "Key discoveries"; `PORTING_LOG.md` § "2026-09-28 - M07".
- fields.csv decodes: `71950_I`=coal, `72101_ab`=cloth=wool, `77743_bc`=cookie, `72043_aJ`=lever — `PORTING_STATUS.md` § "Key discoveries".
- methods.csv decodes: `func_77636_d`=hasEffect, `func_71023_q`=addExperience(points) vs `func_82242_a`=addExperienceLevel, `func_76359_i`=creative-mode, `func_76363_c`=isUnblockable, `func_70874_b`=getGrowingAge, `func_71382_s`=isGuiEnabled — `PORTING_STATUS.md` § "Key discoveries".
- 1.5.2 `ITickHandler/TickType` gone; `Packet132TileEntityData`→`SPacketUpdateTileEntity`; `TerrainGen.saplingGrowTree` persists — `M05_FEASIBILITY.md` § "2".
- 1.8.9 "stable_22" mappings live in gradle cache (`de/oceanlabs/mcp/mcp_stable/22/fields.csv`) — `PORTING_STATUS.md` § "Known problems / blockers"; `HANDOFF.md` § "2".
- IC2: `ic2.api.item.Items` is gone in 1.8.9 IC2 (`jar tf` shows only `IC2Items`) — `M12_FEASIBILITY.md` § "1".
- JEI 1.8.9 is plugin-based (`@JEIPlugin`, `IModPlugin`, `IItemBlacklist`) — `M12_FEASIBILITY.md` § "1".

### Mod-specific (DartCraft port)
- Wrench dismantleables decoded to glass/pane/bookshelf/enchantTable/enderChest/ice/dragonEgg/web — `PROVENANCE.md`; `PORTING_LOG.md` § "2026-09-20 — wrench polish".
- Ghost-tile purge: `Chunk.setBlockState:733-741` auto-creates an empty tile that shadows the restored one — `DEVIATIONS.md` #6; `PORTING_LOG.md` § "ghost-tile hunt".
- Tile sync via description packets + `detectAndSendChanges/updateProgressBar` — `M08_FEASIBILITY.md` § "2".
- Engine numbers: store 25000, cycle energy 250/process, `energyPerProcess = fuel.mod × throttle.mod`, 25-tick piston cycle, gem→1000 mB — `M08_FEASIBILITY.md` § "1.1".
- Infuser numbers: 11 slots, tank 10000, energy 25000 @ 5 MJ/t, costs eff×500 MJ + eff×200 mB, duration `currentMJ/5` (/2 tier≥7), tome cap 2400, pack ≤40 — `M08_FEASIBILITY.md` § "1.1".
- Tome points math: weights 0→1, 1→5, 2→15, 3|4→25, 5|6→50, 7→0; thresholds 96/270/600/1020/1440/2400 → tiers 1-7 — `M04_FEASIBILITY.md` § "2".
- Ore/armor/tree numbers: ore hardness 3.0/resist 10.0, drops 2–4 gems +2–4 XP; tree h4–8; armor material 25/{3,6,4,3}/0 — `M05_FEASIBILITY.md` § "3"; `M07_FEASIBILITY.md` § "1.1".
- ModelBox face-UV layout for mapping Techne skins to baked models — `PORTING_STATUS.md` § "Key discoveries"; `PORTING_LOG.md` § "2026-10-04 - M08 exact-UV".
- Infuser skin bottom half is 100% transparent; engine skin whites are transparent (flattened over white) — `PORTING_LOG.md` § "2026-10-04 - M08 faithful machine shapes".
- `bluedart.fly` was never a registered sound (only fly1-3) — `PORTING_STATUS.md` § "Key discoveries".
- Diagnostic lines appear in `fml-client-latest.log` as `[Server thread/INFO] [STDOUT/]`, never `latest.log` — `PORTING_STATUS.md` § "Key discoveries"; `TESTING.md` § "Lessons".

---

## M. Repeated Mistakes

- Missing model `display` block (items render axis-aligned / oversized): `M02` wrench (`PORTING_LOG.md` § "2026-09-20 — M02 B1+B2"); all 43 M06 models (`TESTING.md` § "M06 ... Hand-pose fix"; `PORTING_LOG.md` § "2026-09-28 - M06 hand-pose fix"); machine item models (`KNOWN_ISSUES.md` C12; `PORTING_LOG.md` § "issues #1-#5 batch").
- Stale incremental jar shipping missing assets: `PORTING_LOG.md` § "2026-09-20 — M01 B1" ("Post-smoke `build/libs` repack proven again"), § "2026-10-04 - M08 machine render fix" ("stale incremental packaging"), and the standing rule in `HANDOFF.md` § "3" item 7.
- Non-square texture stitcher rejection causing missingno: `PORTING_LOG.md` § "2026-10-04 - M08 machine texture fix"; `PORTING_STATUS.md` § "Key discoveries"; `DEVIATIONS.md` #18.
- Vanilla `addRecipe` called with ore-string keys → preInit NPE (same bug class in clipboard and inertCore): `PORTING_LOG.md` § "2026-09-28 - M06 recipe crash fix" ("same class of bug as the clipboard shape, which I had routed correctly").
- Acting from memory / misreading an SRG field: `M03` shimmer size (`field_70545_g`) — `PORTING_LOG.md` § "2026-09-20 — M03 shimmer size fix"; `M06` coal-vs-iron and tome points — `PORTING_LOG.md` § "2026-09-28 - M06 Phase B"; `M07` capabilities inverted — `PORTING_LOG.md` § "2026-09-28 - M07 Phase B".
- "no bug found" declared then re-opened: infuser push. See §P (item 6).

---

## N. Repeated Solutions

- forgeSrc / `javap` / `fields.csv` verification before coding ("NO GUESSING") — `PORTING_LOG.md` § "Standing rules"; `HANDOFF.md` § "3" item 1; applied in `M03`/`M06`/`M07`/`M08` feasibility sections.
- `clean build` + `jar tf` asset verification before deploy — `HANDOFF.md` § "3" item 7; `PORTING_LOG.md` § "2026-10-04 - M08 machine render fix".
- Hash-match deploy, copy with no gradle between, smoke LAST, never re-copy after smoke — `HANDOFF.md` § "3" item 5; `MILESTONES.md` workflow line; `PORTING_LOG.md` repeatedly.
- `addScheduledTask` blanket rule for every network handler — `M03_FEASIBILITY.md` § "2"/"3"; `PORTING_LOG.md` § "M03 Phase B".
- NBT reframed through `ByteBufUtils` instead of manual compressed stream — `M03_FEASIBILITY.md` § "2".
- Numeric IDs → registry-name strings — `M04_FEASIBILITY.md` § "3"; `SOURCE_MAP.md` § "M04"/"M12".
- Square texture crops / flat solid texture for thin parts — `PORTING_LOG.md` § "2026-10-04 - M08 machine texture fix" and § "2026-10-04 - M08 infuser leg/z-fight fix"; `DEVIATIONS.md` #19.
- Multi-element baked models with per-face UVs for faithful shapes — `PORTING_LOG.md` § "2026-10-04 - M08 faithful machine shapes" and § "exact-UV".
- `// FIX` markers + `DEVIATIONS.md` entries for OBVIOUS bugs — `HANDOFF.md` § "3" item 2; `DEVIATIONS.md` #5.
- Cross-milestone stubs = explicit guard + `TODO(Mxx)` + log-and-drop — `M06_FEASIBILITY.md` § "4" R4; `M03_FEASIBILITY.md` § "3".
- Read the INSTANCE `logs/fml-client-latest.log` as the render/texture oracle — `HANDOFF.md` § "2"; `PORTING_STATUS.md` § "Key discoveries".

---

## O. Unverified Assumptions / Unproven Claims

- "M01–M07: DONE" (`PORTING_STATUS.md` § "Where we are") is a status claim not backed by per-milestone test verdicts in `TESTING.md` (M03/M05/M06/M07 remain "AWAITING").
- Shimmer "~95%" residual root cause is suspected, not proven — `KNOWN_ISSUES.md` #7 ("Suspected residual: lighting/normalization").
- User verdicts quoted are qualitative ("good enough for me", "everything behave as before") with no stored logs/screenshots in-repo — `TESTING.md` M02/M03/M04.
- M12 `deobfCompile` offline resolution is a risk, not verified in the doc — `M12_FEASIBILITY.md` § "10" ("confirm an actual `build` resolves it before relying on it").
- Reflection-based compat bodies are assumed to keep working across compat-mod versions — `M12_FEASIBILITY.md` § "10" ("reflection drift").
- Engine TESR classes "never load on the dedicated server" is asserted from a smoke result, not separately proven — `PORTING_LOG.md` § "2026-11-30 - issue #2".
- "byte-identical" texture/PNG claims are asserted (e.g. `PROVENANCE.md`; `SOURCE_MAP.md` M02/M05/M06) but no checksum table is included in the docs.
- M12 parity audit is planned, not performed — `M12_FEASIBILITY.md` § "8" ("Emit a row-per-item PASS/DEVIATION table").
- Claim that BC-provided tiles "no-BC boot verified" rests on one smoke — `HANDOFF.md` § "1"; `KNOWN_ISSUES.md` #6.
- `MILESTONES.md` "Shared completion criteria" (clean build, deployed hash-matched, user-tested checklist PASS, SOURCE_MAP/PORTING_LOG/TESTING updated, KNOWN_ISSUES triaged) are not shown met for M03–M10 in the same doc.

---



################ FILE: extrautilities.md ################
## F. Known Bugs

- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 33): "Known bugs: none open."
- Preserved-but-not-fixed quirks explicitly called out: `PORTING_LOG.md` → `## Milestone 2` → `### Preserved quirks (NOT fixed, per §5)` (line 168): `arrayContain` self-compare, `getMaxSlots` returns 1728 both branches, `ItemSorter` self-comparisons.
- `PORTING_LOG.md` → `## Milestone 12` (line 1055): "leaves drop at the ALTAR pos -- preserved bug".
- `PORTING_LOG.md` → `## Milestone 11` (line 952): "`getNerfVisor` quirk (both branches 1.0, preserved)".
- `PORTING_LOG.md` → `## Milestone 1` (line 60): "`itemSorter` missing-`return` quirk preserved verbatim (not fixed per §5)".
- Deferred open verification (not stated as bugs but unresolved): M12 line 1242 "In-game verification PENDING user retest of all five fixes"; M13 line 1288 "In-game verification PENDING"; M01 lines 108–110.
- NOT STATED: any currently-open, reproducible defect beyond the above; no bug tracker / issue section exists in any doc.

---

## G. Previously Solved Problems

Each is a documented fix round. File: `extrautilities-1.8.9/PORTING_LOG.md` unless noted.

- M01 missing-model magenta cube → asset domain mismatch `assets/extrautils/` ≠ modid `extrautilities`; moved to `assets/extrautilities/` (`### Fix 2026-10-02 — missing model (magenta cube)`).
- M3 magenta mounting faces → carrier cubes use `block/cube`, north=base sprite (`## Milestone 3c`).
- M3 tunnel shading saga → closed as simultaneous-contrast/environmental after pixel measurement (`## Milestone 3f -- Pixel verdict`), later rejected by user and superseded by the XU2 backport (`## Milestone 3g`).
- M3h held spikes upside-down → thirdperson roll 0 → 170.
- M3i dark inventory spikes → unshaded white item quads (no per-quad diffuse opt-out in 1.8.9).
- M3j pick-block missingno → register item models metas 0–11.
- M3k pick-block duplication → canonical damage 0 `getPickBlock`.
- M3l enchanted pick gives plain spike → `getDescriptionPacket`/`onDataPacket` TE sync.
- M10a side-PNG white seams → CUTOUT layer.
- M10b end-stone placement + bonemeal gate fixes.
- M10d dark horizon at conveyor lip → `isOpaqueCube/isFullCube` false.
- M11 GUI overlap + energy-bar hover tooltip fixes.
- M12 fix rounds 1–9 (display transforms, cursed-earth missingno, infinite ingot craft, no explode warning, Kikoku missingno/hollow/attribute keys, staged fuse animation, stale registration regression, continuous-model revert, LawSword removal).
- M14 fix round 10 (wings never render → re-home to a 1.8.9 render layer).
- M15 fix rounds 11–13 (item transform stacking, `setQuadColored()` tint preservation, held-item roll 170).

---

## K. Reusable Technical Knowledge

All citations are `extrautilities-1.8.9/PORTING_LOG.md` unless noted; heading given.

General MC 1.8.9:
- `IIcon`/`registerBlockIcons`/`getIcon` replaced by JSON models; only JSON-referenced textures get stitched (`## Milestone 3c`, lines 299–302).
- Render layer must be set (`getBlockLayer()=CUTOUT`) or transparent sprite texels render opaque (`## Milestone 1` item 12; `## Milestone 4` item 3).
- `getBlockState`/`IBlockState`, `BlockPos`, `EnumFacing` replace `world.getBlock`/`ForgeDirection` (`## Milestone 1` item 4).
- New `IInventory` methods required (`getName/hasCustomName/getDisplayName/getField/setField/getFieldCount/clear/removeStackFromSlot`) (`## Milestone 2` item 4).
- `TileEntity.validate()` needs `super.validate()` (`## Milestone 1` item 8; `## Milestone 11` item 1).
- `BlockCompressed` (MapColor ctor) is gone; use plain `Block` (`## Milestone 7` item 1).
- `BlockCompressedPowered` is the only remaining compressed variant (`## Milestone 7` item 1).
- `isBlockNormalCube` still exists (`## Milestone 8` item 2).
- `canPlaceEntityOnSide` → `canBlockBePlaced`; `tryPlaceItemIntoWorld` → `ItemStack.onItemUse`; `destroyBlock` replaces `func_147480_a` (`## Milestone 5` items 2–3).
- `Blocks.fence` split into per-wood variants (`Blocks.oak_fence`) (`## Milestone 6` item 2).
- `EnumParticleTypes` replaces particle strings; `PlaySoundEvent17` → `PlaySoundEvent` (`## Milestone 1` item 6; `## M9a` item 2).
- `spawnRandomCreature` gone → weighted biome-list pick (`## Milestone 10` M10a; `## Milestone 12` item 3).
- `BlockBush.canPlaceBlockAt` demands `canSustainPlant` (`## Milestone 10` M10b fix saga).
- `IPlantable` loses `getPlantMetadata` (`## Milestone 10` M10b).
- `doesContainerItemLeaveCraftingGrid` gone → `getRemainingItems` (`## Milestone 12` item 8).
- `EnumDifficulty` lives in `net.minecraft.world`, not `.util` (`## Milestone 13` → `### Tests`).
- `getExplosionResistance` 6-arg gone → state-sensitive `(World,BlockPos,Entity,Explosion)`; `explosion.exploder` is private (`## Milestone 9` M9b item 3).
- `EntityItem.age` is private with no setter; `setDead()` is operative (`## Milestone 12` item 5).
- `ItemColors`/`BlockColors` tint stage does not exist (`## Milestone 12` fix round 4 / `## Milestone 15` item 2).
- There is NO per-quad diffuse opt-out in 1.8.9 `BakedQuad` (the 1.10.2 flag `XU2` relies on is absent) (`## Milestone 3i`).
- `ItemModelMesher` per-meta cache is checked BEFORE the mesh — registering meta 0 pins the sprite (`## Milestone 12` fix round 4).
- 1.8.9 blends item quads with stock src-alpha in hand and GUI; bake alpha directly (`## Milestone 12` fix round 3).
- `ForgeHooksClient.handleCameraTransforms` applies the perspective map INSTEAD of JSON `display` for `IPerspectiveAwareModel` (`## Milestone 3h`).
- Third-person held items render inside `RendererLivingEntity` with `scale(-1,-1,1)`, requiring roll 170 for asymmetric full blocks (`## Milestone 15` fix round 13, lines 1474–1480; `RENDERING.md` → `## Drum (M15)`).
- `RenderItem.renderQuads` overwrites baked vertex colours via `LightUtil.renderQuadColor`; use `builder.setQuadColored()`/`IColoredBakedQuad` (ModelDynBucket pattern) (`## Milestone 15` fix round 12).
- Stitched sprites must be square/power-of-two; `rwtemaBlade.png` (18×87) fails the square-sprite stitch (`## Milestone 12` fix round 5/6).
- Baked JSON has no per-layer alpha; bake alpha into PNGs instead (`## Milestone 12` fix rounds 2–3).

General Forge:
- Register event handlers by INSTANCE on `MinecraftForge.EVENT_BUS` (class registration silently fails) (`## Milestone 1` item 14).
- Item models registered at end of preInit via `ModelLoader` (`## Milestone 1` item 15); install dynamic models at `ModelBakeEvent` (`## Milestone 3b`, `## Milestone 15` item 2).
- `ForgeHooks.onPickBlock` matches hotbar by strict `isItemEqual` (item + damage) + tags (`## Milestone 3k`).
- Minimal `SimpleNetworkWrapper` suffices for small packets (`## Milestone 10` M10c; `## Milestone 14` item 2).
- Embedded RF/Capability API allowed when a mod-independent behavior needs energy (`DEPENDENCIES.md` lines 13–16; `## Milestone 11` item 2).
- `RenderPlayerEvent.Specials.Post` is never posted in 1.8.9 forgeSrc; use a render layer (`## Milestone 14` fix round 10).
- `BlockContainer.getRenderType` returns -1 by default → override to 3 or the block is invisible (`## Milestone 10` M10c).
- Reobf `javap` rule: vanilla overrides are `func_*`; Forge-added methods keep dev names (pattern across every `### Tests`).

Version-specific (1.8.9 vs 1.7.10 / 1.10.2 / 1.12.2):
- `builtin/generated` is the equivalent of the 1.7.10 flat billboard item (`RENDERING.md` → `## Chandelier (M6)`).
- `TextureComprBlock` runtime stitch → offline pre-baked PNGs with verbatim math (`## Milestone 9` M9b item 4; `RENDERING.md` → `## Compressed Cobblestone (M9b)`).
- `LiquidColorRegistry` IIcon key → fluid `getStill()` ResourceLocation, same CIELab average (`## Milestone 15` item 3).
- 1.7.10 `IItemMultiTransparency` overlay pass → JSON `layer1` (no per-layer alpha) (`## Milestone 12` fix round 2; `RENDERING.md` → `## Unstable line (M12)`).
- 1.10.2 `BakedQuad` diffuse flag has no 1.8.9 equivalent (`## Milestone 3i`).
- Extra Utilities source asset folder `assets/extrautils/` must be renamed to match lowercased modid `extrautilities` (`## Milestone 1` → `### Fix 2026-10-02`).

Mod-specific:
- XU2 spike construction: thin base slab + 4 single-sided triangular fins, discrete slab shades (0.5/1.0/0.8/0.8/0.6/0.6), continuous fin shade `a2*0.6+b2*0.75+0.25b+c2*0.8` (`## Milestone 3g`).
- XU drum capacities 256,000 mB (iron) / 65,536,000 mB (bedrockium); comparator = `amount*14/capacity` floor + 1 (`## Milestone 15`).
- XU source recipe line refs (e.g., magnum torch `ExtraUtils.java:1749-1755`, drum `1757-1762`) (`## Milestone 1`, `## Milestone 15`).
- XU `ExtraUtils|Rain` / `XU|Flying` PlayerPersisted keys (`## M9a`; `## Milestone 14`).

---

## M. Repeated Mistakes

Recurring failure patterns evident across fix rounds (all `extrautilities-1.8.9/PORTING_LOG.md`):
- Incorrect item perspective transforms: M3h (roll 0 vs 170), M12 fix round 1 (missing `display`), M15 fix rounds 11 & 13 (roll/transform). Same root theme three times.
- Baked vertex colours overwritten/ignored by render path: M3i (double-darken), M15 fix round 12 (`setQuadColored`).
- Asset format/stitching constraints: M12 fix round 5/6 (NPOT/non-square sprite).
- Transparent texture trim rendered opaque under SOLID: M4 (fix) and M10a (fix) — same mistake documented twice.
- Registration left inconsistent: M12 fix round 7 (stale `registerItemVariants` left beside new live registration → regression).
- Model registered for meta 0 only when metadata varies: M3j (per-meta item models) and M12 fix round 4 (per-meta cache pinning).

---

## N. Repeated Solutions

- Baked JSON models instead of TESR for static geometry (M1–M11; `RENDERING.md` decisions).
- Bounds-cropped UVs replicating ISBRH `getInterpolatedU(renderMin*16)` — "M4 precedent" reused M10/M11 (`## Milestone 10` M10a, `## Milestone 11` item 3).
- `super.validate()` — "M1 precedent" reused M11 (`## Milestone 11` item 1).
- `ItemBlockMetadata` reuse — M4, M9b, M15 (`## Milestone 9` M9b item 1; `## Milestone 15` item 1).
- Chat printed locally instead of `PacketTempChat` — "M9 precedent" reused M15 (`## Milestone 15` item 7).
- `getDescriptionPacket`/`onDataPacket` TE sync — M3l precedent reused M15 (`## Milestone 15` item 5).
- `ModelBakeEvent` install handler — spike precedent reused Drum (`## Milestone 15` item 2).
- Vanilla hand transforms adopted verbatim (`dandelion.json`) — M6 reused M10b (`RENDERING.md` → `## Ender Lily (M10b)`).
- Pre-baking runtime-generated textures offline — M9b reused M12 (`## Milestone 12` fix round 4).
- Embedded RF API exception — M4 extended to M11 (`ARCHITECTURE.md` lines 53–54).

---

## O. Unverified Assumptions

- "Enderman teleport denial + spawner/cursed-earth exemption need live verification" — `PORTING_LOG.md` → `### Remaining issues (M01)` (lines 108–110); declared verified later at line 111 (see P).
- "`hasTileEntity` always true … Identical in game" — stated as a safe equivalence, later reverted as lower fidelity (`PORTING_LOG.md` → `## Milestone 3` item 3, line 219–222; reverted in `## Milestone 3b` line 285–286).
- "sendUsePacket dropped (server runs the same path; documented)" — `PORTING_LOG.md` → `## Milestone 10` M10b.
- "energy trash can interoperates when RF mods are present, voids standing alone" — `DEPENDENCIES.md` lines 5–7 (no test citation).
- "No Baubles/EE3/TCon/Thaumcraft shims" assumed acceptable isolation — `DEPENDENCIES.md` lines 30–31; `ARCHITECTURE.md` lines 53–57.
- Every "user-verified in game" claim is documentation-asserted; the audit cannot confirm it (rule: never assume completeness from doc claims).
- `## Milestone 3b` explicitly frames equivalence as proven from sources "before shipping (evidence, not assumption)" — i.e., other claims not so framed remain assumption-class (`PORTING_LOG.md` lines 262–263).
- NOT STATED: any formal assumption register; assumptions are scattered inline.

---



################ FILE: ic2-classic.md ################
## F. Known Bugs

### F.1 `ic2 classic\`
- `ic2 classic\KNOWN_ISSUES.md` §M04: "OPEN: cursor invisible only in IC2 GUIs (clicks work, no log trace)." and "UNATTRIBUTED: cursor invisible in GUIs."
- `ic2 classic\KNOWN_ISSUES.md` §M04 Batch 9b: "STILL OPEN after R9b: cable-hand look ... fibre close-up ... and the untested M04 behaviors (EU numbers, overvoltage, detector/splitter/transformer, foam, luminator light, hoppers, drops, MP sync)."
- `ic2 classic\KNOWN_ISSUES.md` §M10: "One native OpenAL audio-init crash observed (environmental, unrelated, intermittent...)"; and "Root cause of the dispatch failure never found" (invisible crop TESR, polish 1/1b/1c).
- `ic2 classic\KNOWN_ISSUES.md` §M12 (2026-11-29/30): fixed mining-laser `OreDictionary` NPE crash and 13 item icon sheet-index/tint issues, both "user retest pending".
- `ic2 classic\KNOWN_ISSUES.md` §M01 temporary items: "M01-T1 `!` `CreativeTabIC2` uses TEMP vanilla icon stand-ins".

### F.2 `porting ic2c to 1.8.9 project\`
- `...\PORTING\PORTING_STATUS.md` §Known bugs: "none open."
- Open-but-tracked issue items appear as hotfixes "awaiting client re-test": `...\scripts\MANUAL_CLIENT_TEST.md` headings "Hotfix - crop black-patch rendering (L-024a) - SERVER-VERIFIED, awaiting client re-test", "Hotfix - crop right-click NPE (L-024a) - SERVER-VERIFIED, awaiting client re-test", "Slice L-024a ... - SERVER-VERIFIED, awaiting client test".
- `...\PORTING\PORTING_STATUS.md` reactor-chamber hotfix entry: "**Client re-test pending.**"
- `...\PORTING\AUDIT.md` §Result: "the only new decl diff remains `ItemDisplayIcon` missing `ICustomModeledItem`."

---

## G. Previously Solved Problems

### G.1 `ic2 classic\` (cites `KNOWN_ISSUES.md` / `PORTING_LOG.md`)
- Dedicated-server crash from eager `TextureAtlasSprite[]` in `Ic2Icons.addSprite()` (§Runtime: "FIXED (M02) ... lazy-array fix applied").
- TESR vertex-order root cause (black slabs/horizon spikes) (§M04: "`RenderCable.quad()` wrote BLOCK vertices as pos/tex/color/lightmap/normal, but BLOCK = POSITION/COLOR/TEX/LIGHTMAP with no NORMAL").
- TESR lighting (entity GL on vs off) (§M04 polish 3: "New central `RenderCable.preRender/postRender`").
- Opaque-cell zero-light → per-face neighbor brightness (§M04 polish 5).
- Item missingno chain: `builtin/entity` routing → wrong modern parent names → stitched-only texture refs → file-backed slice PNGs (§M04 polish batches 4–7).
- Batch-9b parent+elements JSON rejection (§M04: "1.8.9's deserializer rejects with 'found both'").
- MCP/MIXED jar (`:reobfJar` stale) and `runServer` repack of `build/libs` (§Build hygiene).
- M05 stride-16 slicer bug and up-row bug (§M05 polish 1/2).
- M08 crafting empty-grid/single-log (`instanceof ArrayList` vs 1.8.9 `List` oredict) (§M08 polish 4).
- M12 quantum armour tint (`getColorFromItemStack` calls `getColor()` unconditionally) (§M12 / PORTING_LOG 2026-11-30).
- 2026-11-30 cable registry-name bake key (`"cable"` → `"cableBlock"`) and 64 item-model `display.thirdperson` (`RENDERING_MIGRATION.md` §Post-deploy regression fix).

### G.2 `porting ic2c to 1.8.9 project\` (cites `...\PORTING\AUDIT.md` §Fixed by this audit + `PORTING_STATUS.md`)
- Thermal Generator missing "AM Heat"/"EU/tick" readout (#1); `IClickable` fluid fill never wired (#2); fluid still sprites not stitched (#3); GUI tooltips not drawn (#4); thermal hot-block overlay missing (#5); `SlotReactor` reactor never assigned (#6, source bug); L-003 network substitution removal (#7); missing base `TileEntityBlock` registration causing NBT save failure (#8); unsigned Bit8/16/24 network decode (#9).
- Audio rev2 channel storm, rev3 `ISound` re-play crash, rev5 live volume (`...\PORTING\STATE.md`).
- Reactor-chamber chunk-load recursion `StackOverflowError`; world-join machine-face flicker; frozen GUIs; machine sound-upgrade no-op; machine loop sound sticking; crop right-click NPE/black-patch/atlas-bleed/Ctrl-reveal (`...\PORTING\PORTING_STATUS.md` §Done + hotfix entries).
- 1c rev3 swapped `isVertical`/`isHorizontal` MCP axis helpers (`...\PORTING\STATE.md`).

---

## K. Reusable Technical Knowledge

### K.1 General MC 1.8.9
- 1.8.9 has ONE texture atlas; `getTextureType()` gone (`ic2 classic\RENDERING_NOTES.md` §Source systems).
- 1.8.9 derives block-state ids as `blockId << 4 | metadata` — only 16 states per block (`...\PORTING\STATE.md` §Key 1.8.9 deltas).
- `TileEntity.getDescriptionPacket`/`onDataPacket` (`S35PacketUpdateTileEntity`) is the TE-description sync; `markBlockForUpdate` queues it (`...\PORTING\STATE.md` §Key deltas).
- Container window properties are **shorts** → split large values into two 16-bit halves (`...\PORTING\STATE.md` §Key deltas; `...\PORTING\ARCHITECTURE.md` §K).
- `net.minecraft.util.math.{BlockPos,AxisAlignedBB}` → `net.minecraft.util.{BlockPos,AxisAlignedBB}` (`...\PORTING\STATE.md`).
- `IBlockState` has no `isFullCube()` → `state.getBlock().isFullCube()` (`...\PORTING\STATE.md`).
- `net.minecraft.block.SoundType` absent → `Block.SoundType` via `setStepSound` (`...\PORTING\STATE.md`).
- 1.9+ `BlockColors`/`ItemColors` registries absent; block tint via `Block.colorMultiplier`, item tint via `Item.getColorFromItemStack` (`...\PORTING\STATE.md`).
- `net.minecraft.util.SoundEvent` does not exist; use String sound names + `sounds.json`; client-side `World.playSoundEffect` is a no-op (`...\PORTING\API_DELTA.md` §1.1; `...\PORTING\STATE.md`).
- No off-hand / `EnumHand`; collapse interact signatures (`...\PORTING\API_DELTA.md` §1.2).
- `ItemStack.EMPTY`→`null`; `stack.stackSize` public field (`...\PORTING\API_DELTA.md` §1.3).
- `OreDictionary.getOreIDs` throws if `stack == null` OR `stack.getItem() == null` (1.7.10 tolerated) (`ic2 classic\PORTING_LOG.md` 2026-11-29).
- `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally; only negative result means "no tint" (`ic2 classic\PORTING_LOG.md` 2026-11-30).
- `EnumHelper.addArmorMaterial` 5-arg form `(name, textureName, durability, reduction, enchant)` (`ic2 classic\API_CHANGES.md` §M12).
- `RenderingRegistry.addNewArmourRendererPrefix` GONE in 1.8.9 (`ic2 classic\API_CHANGES.md` §M12).
- `Item.getRegistryName()` returns a String in 1.8.9 (not `ResourceLocation`) (`...\PORTING\API_DELTA.md` §2.31).
- `ModelResourceLocation` is client-only; eagerly constructing it server-side throws `NoClassDefFoundError` via Forge `SideTransformer` (`...\PORTING\API_DELTA.md` §2.31).
- `MinecraftServer.getPlayerList()` → `getConfigurationManager()`; `OutputBuffer.writeForgeEntry`/`InputBuffer.readForgeRegistryEntry` for 1.8.9 registry interfaces (`...\PORTING\STATE.md`).

### K.2 General Forge
- Forge `Configuration` API identical 1.10.2/1.8.9; `guiFactory` mechanism exists (`...\PORTING\ARCHITECTURE.md` §J).
- `ConfigChangedEvent` exposes public fields (`modID`) not getters (`...\PORTING\ARCHITECTURE.md` §J).
- Forge channel API (`NetworkRegistry.newChannel`, `FMLIndexedMessageToMessageCodec`, `SimpleChannelInboundHandler`, `FMLOutboundHandler`) and `IThreadListener` main-thread scheduling exist on 1.8.9 (`...\PORTING\ARCHITECTURE.md` §N; `ic2 classic\KNOWN_ISSUES.md` #1).
- `@NetworkField` retention must be RUNTIME (`...\PORTING\ARCHITECTURE.md` §N).
- Forge Energy `IEnergyStorage` absent in 1.8.9 (`...\PORTING\ASSUMPTIONS.md` A-12; `...\PORTING\DEPENDENCIES.md`).

### K.3 Version-specific (1.8.9 rendering/model pipeline)
- JSON model may NOT combine `"parent"` + `"elements"` (throws "found both"); sub-cube item models are elements-only (`ic2 classic\RENDERING_NOTES.md` #9; `...\PORTING\RENDERING.md` §landmines).
- Flats use `builtin/generated` (as diamond.json); cubes use `block/cube` (as stone.json) — `item/generated`/bare `cube`/`block/block` do not exist (`ic2 classic\RENDERING_NOTES.md` #6/#9).
- Item JSONs must reference real texture FILEs, never stitched-only sprite names (orphans SubIcons → orange world/missing items) (`ic2 classic\RENDERING_NOTES.md` #5).
- TESR-only blocks (`getRenderType()==2`) ship NO blockstate file (vanilla chest pattern) (`ic2 classic\RENDERING_NOTES.md` #4).
- BLOCK vertex order = POSITION, COLOR, TEX, LIGHTMAP; **no NORMAL** (calling `.normal()` overwrites POSITION) (`ic2 classic\RENDERING_NOTES.md` #1; `...\PORTING\RENDERING.md` §Vertex rules). ITEM = POSITION, COLOR, TEX, NORMAL, PADDING_1B, no LIGHTMAP.
- TESR pass runs with entity GL lighting ON; disableLighting + alpha cutout around BLOCK batches (`ic2 classic\RENDERING_NOTES.md` #2).
- Opaque TESR cells store 0 light; light per-face from neighbor cell (`ic2 classic\RENDERING_NOTES.md` #3).
- `FaceBakery` diffuse: DOWN 0.5, UP 1.0, N/S 0.8, W/E 0.6; `ao=false` where needed (`...\PORTING\RENDERING.md` §Vertex rules).
- Sheet stride = full sheet width, never cell width (`ic2 classic\RENDERING_NOTES.md` #9 STRIDE WARNING; `...\PORTING\RENDERING.md`).
- `LayerHeldItem` applies extra 0.375 scale to `renderType==2` items — do not double-apply (`...\PORTING\RENDERING.md` §landmines).
- 3D ItemBlock cubes need `display.thirdperson` or identity transforms (full-size in hand) (`ic2 classic\RENDERING_MIGRATION.md` §Post-deploy fix).
- Bake is keyed by **blockstate location**, not model location (`...\PORTING\RENDERING.md` §Model location/bake-key rule; `ic2 classic\PORTING_LOG.md` M10 polish 2b).
- `ibakedmodel` has no state argument in 1.8.9 → use Forge `ISmartBlockModel` + `getExtendedState` (`...\PORTING\ARCHITECTURE.md` §L; `ic2 classic\RENDERING_MIGRATION.md`).

### K.4 Mod-specific (IC2 Classic, both upstreams)
- Custom network stack on raw Netty with `FMLIndexedMessageToMessageCodec`, no SimpleNetworkWrapper (`ic2 classic\ARCHITECTURE.md` §Networking; `...\PORTING\ARCHITECTURE.md` §N).
- 84 TileEntities / 34 block classes / 55 Guis / 40 Containers / 625 `Ic2Items` stacks (1.7.10: `ic2 classic\PORTING_STATUS.md` §Key discoveries).
- 1389 source files partitioned into 15 ledger rows (1.10.2: `...\PORTING\FEATURE_LEDGER.md`).
- Sprite-sheet subdivision via `SubIcon extends TextureAtlasSprite` + custom `IBakedModel` pipeline (`...\PORTING\ARCHITECTURE.md` §A).
- `baubles.api` and CraftGuide API bundled inside the JAR (`ic2 classic\PROVENANCE.md`/§External surface).
- MCP axis-helper trap: `EnumFacing.Axis.isVertical`/`isHorizontal` swapped (`...\PORTING\STATE.md`; `...\PORTING\ARCHITECTURE.md`).
- `FloatingTickCount` / jetpack flight via `Platform.resetPlayerInAirTime` (`ic2 classic\API_CHANGES.md` §M12).
- `runServer` repacks `build/libs/*.jar` (both projects independently — `ic2 classic\HANDOFF.md`; `...\PORTING\ASSUMPTIONS.md` A-13).

---

## M. Repeated Mistakes

- **Texture-sheet slicer errors, multiple times** (`ic2 classic`): entry-relative instead of
  sheet-stride indexing (`KNOWN_ISSUES.md` §M05 polish 1); `up` row 0 duplicated into all 14 files
  (polish 2); M12 wrong cells / transparency checker (PORTING_LOG 2026-11-30). `RENDERING_NOTES.md`
  #9 calls stride and up-row "bitten once" each and mandates the "84/84 rule, not spot-checks".
- **JSON model mistakes**: modern parent names (`item/generated`, bare `cube`) that do not exist on
  1.8.9 (`KNOWN_ISSUES.md` §M04 polish 6); combining parent+elements (`KNOWN_ISSUES.md` §M04 batch 9b);
  blockstate files shipped as 39-byte stubs (M07 polish 2b); wrong bake key (`ic2 classic\PORTING_LOG.md`
  M10 polish 2b).
- **Wrong registry name in a bake installer** (`"cable"` vs `"cableBlock"`) — `RENDERING_MIGRATION.md`
  §Post-deploy regression fix.
- **MCP/MIXED reobf jars** recurring (M04 incident; batch-8 `C181…`; see `KNOWN_ISSUES.md` §Build hygiene).
- **Stale "read this first" banners**: `ic2 classic\PORTING_STATUS.md` header still says M11/M12-Phase-A
  while §Known problems and `KNOWN_ISSUES.md`/`HANDOFF.md` say M12 Phase B code-complete (see P).
- **Forgetting a base TE registration** (`...\PORTING\AUDIT.md` #8 "the base `TileEntityBlock` ... was
  never registered").
- **Crafting-output type check bug** (`instanceof ArrayList` vs 1.8.9 `List` oredict) — `ic2 classic`
  M08 polish 4.
- **Eager client-only class construction server-side** (eager `TextureAtlasSprite[]`, `ic2 classic` M02;
  eager `ModelResourceLocation[]`, `...\PORTING\API_DELTA.md` §2.31).

---

## N. Repeated Solutions

- **clean build + wide two-direction SRG javap before every deploy** (`ic2 classic\KNOWN_ISSUES.md`
  §Build hygiene; `...\PORTING\TEST_MATRIX.md` §Automated checks #2).
- **Deploy with NO gradle invocation between verify and copy; smoke LAST** (`ic2 classic\HANDOFF.md`;
  `...\PORTING\ASSUMPTIONS.md` A-13; `...\PORT_PLAN.md` §Cross-slice rules).
- **Elements-only sub-cube item models, no parent** (`ic2 classic\RENDERING_NOTES.md` #9;
  `...\PORTING\RENDERING.md`).
- **`builtin/generated` for flats, `block/cube` for cubes** (`ic2 classic\RENDERING_NOTES.md` #6).
- **Slice sheet tiles to file-backed PNGs** (`ic2 classic\KNOWN_ISSUES.md` §M04 polish 7).
- **Force-verify every new sheet family with a full 6-face sweep, no spot-checks** (`ic2 classic\RENDERING_NOTES.md` #9).
- **Null-guard unported item fields** (crop right-click NPE: `...\PORTING\PORTING_STATUS.md`; laser
  oredict NPE: `ic2 classic\PORTING_LOG.md` 2026-11-29).
- **`ao=false` for crossed plant quads; `uvLocked=false` + half-texel UV inset for atlas bleed**
  (`ic2 classic\TESTING.md` §M10; `...\PORTING\PORTING_STATUS.md` crop black-patch entry).
- **Per-face neighbor light for opaque TESR cells** (`ic2 classic\RENDERING_NOTES.md` #3).
- **Thread-schedule packet handling onto the main thread** (`ic2 classic\KNOWN_ISSUES.md` §M04 polish 5).
- **Post-slice structural audit + triage to FIXED/DEFERRED** (`...\PORTING\AUDIT.md` §Ritual).
- **Smoke harness reads both console and `fml-server-latest.log`; whitelists dev-env noise**
  (`...\PORTING\PORTING_LOG.md` §P0).

---

## O. Unverified Assumptions

- `...\PORTING\ASSUMPTIONS.md` A-02: "Behaviour baseline is **source-derived**, not observed: no
  1.10.2 runnable instance was launched." → parity measured against source semantics only.
- `...\PORTING\ASSUMPTIONS.md` A-07: "**SAVE COMPAT = no** ... (ASSUMED)".
- `...\PORTING\ASSUMPTIONS.md` A-11: rendering architecture "**portable**" to 1.8.9 (marked cleared).
- `...\PORTING\ASSUMPTIONS.md` A-14: "Client UI behaviour ... can only be verified by the user's
  in-client test; assistant marks such rows **UNVERIFIED-CLIENT**."
- `ic2 classic\KNOWN_ISSUES.md` §M04 U-status "CLOSED in code ... (in-game proof pending user test)".
- `ic2 classic\M05_FEASIBILITY.md`/`M06_FEASIBILITY.md` legend: `[I]` = inference; `[U]` = unknown.
- `ic2 classic\PORTING_STATUS.md` line 231: "Atlas single-map design DECIDED + implemented (was the
  biggest risk)."
- `ic2 classic\M13_FEASIBILITY.md` §8: "No impossibilities" (a feasibility opinion, not verification).

---



################ FILE: jei.md ################
## F. Known Bugs

These are documented issues/defects (some are accepted deviations, some are open runtime concerns). All are **document claims** unless tied to a log.

1. **Modded brewing recipes not enumerable / only partially shown** — `FEATURE_LEDGER.md`, row F15 notes: "vanilla-only brewing tab (modded recipes not enumerable, partial FEATURE-LOSS)"; `PORTING_LOG.md`, `## Behavioral deviations`, item 4: "Brewing tab vanilla + enumerable-modded only (opaque IBrewingRecipe impls logged, not shown)."
2. **Keybind Ctrl modifiers lost (O/F become plain)** — `PORTING_LOG.md`, `## Behavioral deviations`, item 1; `API_DELTA.md`, A07: "Ctrl+O / Ctrl+F bindings lose their modifier (documented deviation)".
3. **Potion-shift overlay suppression dropped** — `API_DELTA.md`, A18; `PORTING_LOG.md`, `## Behavioral deviations`, item 2.
4. **Tipped-arrow content dropped** — `API_DELTA.md`, A09; `FEATURE_LEDGER.md`, F13; `PORTING_LOG.md`, `## Behavioral deviations`, item 3.
5. **Colors world-independent only** — `PORTING_LOG.md`, `## Behavioral deviations`, item 6: "Colors via getColorFromItemStack/colorMultiplier (world-independent only)."
6. **Translator server-side falls back to raw key** — `PORTING_LOG.md`, `## Behavioral deviations`, item 7.
7. **Tooltip ignores ItemStack** — `PORTING_LOG.md`, `## Behavioral deviations`, item 8.
8. **No model-override handling** — `PORTING_LOG.md`, `## Behavioral deviations`, item 9.
9. **Fake world render distance hard-coded 8** — `PORTING_LOG.md`, `## Behavioral deviations`, item 10.
10. **Dev-environment FML errors (not JEI code):** `runServer1.log` / `runClient1.log` show `The binary patch set is missing…`, `FML appears to be missing any signature data…`; `runServer1.log` additionally shows `Error processing element TerminalConsole: CLASS_NOT_FOUND` and `Unable to locate appender Console…`. These recur in all 1.8.9 ForgeGradle dev runs (also present in Phase 0 `runServer.log`/`runClient.log`).
11. **AWT exception on shutdown** — `runServer.log`, line 172: `Exception in thread "AWT-EventQueue-0"`; `runServer1.log`, line 68. Present in both phase runs.

> No user-facing crash or functional bug is recorded as **open** in the post-port client run. The known limitations above are all declared deviations.

---

## G. Previously Solved Problems

Derived from `compile1.log`–`compile5.log`, `fixbatch2.ps1`, `fixbatch3.ps1`, `bulk-rename.ps1`, and `PORTING_LOG.md`, `## Tests`.

1. **`mcp.MethodsReturnNonnullByDefault` absent in 1.8.9** → 26 `package-info.java` "package mcp does not exist" + "cannot find symbol" (`compile1.log`); fixed by stripping annotation/import (`fixbatch2.ps1`; `PORTING_LOG.md`, `## What was done`, "package-info: mcp.MethodsReturnNonnullByDefault stripped").
2. **Event getters absent (methods are fields)** → `event.getGui()`, `event.getMouseX()/getMouseY()`, `event.getWorld()`, `eventArgs.getModID()`, `event.getException()` errors (`compile1.log`); fixed to field access (`fixbatch2.ps1`).
3. **`BackgroundDrawnEvent.mouseX/mouseY` are private** → after the field replacement, `compile2.log` reports "mouseX has private access in BackgroundDrawnEvent"; per `PORTING_LOG.md`, S4 "BackgroundDrawnEvent getters kept, DrawScreenEvent fields used".
4. **`KeyBinding.isActiveAndMatches(int)` absent in 1.8.9** → errors in `InputHandler.java` and `RecipesGui.java` (`compile1.log`); `PORTING_LOG.md`, S4: "KeyBindings.isActiveAndMatches helper (code-match only)".
5. **`Item.getRegistryName()` returns `String` in 1.8.9** → "incompatible types: String cannot be converted to ResourceLocation" in `StackHelper`, `ModIdUtil`, `CommandUtil`, `CommandUtilServer`, `ErrorUtil`, `ItemStackHelper` (`compile1.log`); fixed with `new ResourceLocation(...)` (`fixbatch3.ps1`).
6. **`NBTBase` vs `NBTTagCompound`** → `StackHelper.java:396` (`compile1.log`/`compile2.log`); fixed with `((NBTTagCompound) …).copy()` (`fixbatch3.ps1`).
7. **`Minecraft.IS_RUNNING_ON_MAC` absent** → fixed to `Minecraft.isRunningOnMac` (`fixbatch2.ps1`); `PORTING_LOG.md`, S5 lists related case fixes.
8. **`IChatComponent.getStyle()` absent** → fixed to `getChatStyle()` (`fixbatch2.ps1`).
9. **`Property.setComment(String)` absent** → fixed to `.comment = (...)` (`fixbatch2.ps1`).
10. **`RenderItem.renderItemAndEffectIntoGUI` arity** → `compile1.log` required `ItemStack,int,int`; `PORTING_LOG.md`, S6: "renderItemAndEffectIntoGUI 3-arg".
11. **`GuiUtils.drawHoveringText` arity** → `compile1.log` required `List<String>,int,int,int,int,int,FontRenderer`; `PORTING_LOG.md`, `## Behavioral deviations`, item 8; S6 "TooltipRenderer drops ItemStack arg".
12. **`FakeClientPlayer.isSpectator()` is abstract in 1.8.9** → `compile1.log`; `PORTING_LOG.md`, S6: "FakeClientPlayer keeps isSpectator (abstract in 1.8.9) but not isCreative". Also listed under failures: "FakeClientPlayer override wrongly dropped then restored as required-abstract".
13. **`WorldProvider` abstract / `IChunkProvider` abstract methods** → `FakeClientWorld.java` errors across compile1–compile4 (`getRenderDistanceChunks`, `saveExtraData`, `recreateStructures`, `getLoadedChunkCount`, `getStrongholdGen`); `PORTING_LOG.md`, `## Tests`: "4-iteration IChunkProvider stub completion (read full interface, then done)"; S6: "full IChunkProvider stubs, getRenderDistanceChunks=8"; also "WorldProviderSurface".
14. **`player.dropItem(ItemStack, boolean)` → `(Item, boolean)`** → `BasicRecipeTransferHandlerServer.java:90` (`compile1.log`); `PORTING_LOG.md`, S6: "BasicRecipeTransferHandlerServer random-drop idiom".
15. **`@MethodsReturnNonnullByDefault` etc. — see 1.**
16. **AT re-derivation** (mechanical, pre-compile): `STATE.md`, `## Gates passed`, Phase 2: "AT re-derived (4 entries verbatim, 2 RenderItem entries repathed to renderer/entity, SRG confirmed via joined.srg)".

---

## K. Reusable Technical Knowledge

### K.1 General Minecraft 1.8.9

1. **Items/Blocks fields are lowercase** — `API_DELTA.md`, A09: "1.8.9 Items fields are lowercase (`potionitem`, `brewing_stand`, `spawn_egg`, `skull`, `enchanted_book`, `banner`; Blocks `crafting_table`, `furnace`)."
2. **No text-component classes; use `ChatComponent*` + `IChatComponent`; text formatting is `EnumChatFormatting`** — `API_DELTA.md`, A04/A05.
3. **`I18n.format(key)` reproduces `translateToLocal`; `Locale.translateKeyPrivate` returns the key when missing** — `API_DELTA.md`, A06.
4. **`KeyBinding` has only `(String,int,String)`; no `KeyConflictContext`/`KeyModifier`** — `API_DELTA.md`, A07.
5. **Event objects: many "getters" are public fields; but `BackgroundDrawnEvent.mouseX/mouseY` are private (use getters)** — `API_DELTA.md`, A18/A21; `fixbatch2.ps1`; `compile2.log`.
6. **`Item.getRegistryName()`/`Block.getRegistryName()` return `String`** (wrap in `new ResourceLocation(...)`) — `fixbatch3.ps1`; `compile1.log`.
7. **`IChatComponent` has `getChatStyle()` not `getStyle()`; `ForgeConfiguration.Property.comment` is a field, not `setComment`; `CommandEvent.exception` is a field** — `fixbatch2.ps1`.
8. **`RenderItem` lives in `client.renderer.entity`; `renderModel` is private; `renderItemAndEffectIntoGUI` takes `(ItemStack,int,int)`; no `getItemModelWithOverrides`** — `API_DELTA.md`, A01/A02/B; `PORTING_LOG.md`, S4.
9. **`IBakedModel` is at `client.resources.model`; `VertexBuffer`→`WorldRenderer`; `DefaultVertexFormats.POSITION_TEX` exists** — `API_DELTA.md`, A11.
10. **No `ForgeRegistries`; use `Block.blockRegistry` / `Item.itemRegistry`** — `API_DELTA.md`, A14.
11. **`CreativeTabs.creativeTabArray` and the typo'd `displayAllReleventItems(List)`** — `API_DELTA.md`, A24.
12. **`FluidContainerRegistry.BUCKET_VOLUME` = 1000 (not `Fluid.BUCKET_VOLUME`); no fluid capability in 2318 → legacy `IFluidContainerItem`/`FluidContainerRegistry`** — `API_DELTA.md`, A13/A25.
13. **No `CrashReportCategory.setDetail` → `addCrashSectionCallable(String, Callable<String>)`** — `API_DELTA.md`, A12.
14. **Sounds are strings: `PositionedSoundRecord.create(...)` and `World.playSoundEffect(...)`; no `SoundEvents`/`SoundCategory`** — `API_DELTA.md`, A10.
15. **No `PotionType`/`PotionUtils`/`PotionTypes`; 1.8.9 brewing uses metadata + `PotionHelper` + `BrewingRecipeRegistry`; `PotionHelper.doReaction` absent; `applyIngredient` present** — `API_DELTA.md`, A08.
16. **No `Items.TIPPED_ARROW`/`LINGERING_POTION`** — `API_DELTA.md`, A09.
17. **`Minecraft.IS_RUNNING_ON_MAC` → `Minecraft.isRunningOnMac`; `Minecraft.getConnection()` → `getNetHandler()`; `addToSendQueue` not `sendPacket`** — `fixbatch2.ps1`; `API_DELTA.md`, A20.
18. **`EntityPlayer` has no `isCreative()`/`isSpectator()` → `capabilities.isCreativeMode`; `isSpectator()` is abstract on `EntityPlayer` in 1.8.9** — `API_DELTA.md`, A22; `PORTING_LOG.md`, S6.
19. **`WorldProvider` is abstract (use `WorldProviderSurface`); `World` ctor is `(ISaveHandler, WorldInfo, WorldProvider, Profiler, boolean)`; `IChunkProvider` has no `getLoadedChunk`; `EmptyChunk(World,int,int)` present** — `API_DELTA.md`, A16; `PORTING_LOG.md`, S6.
20. **`ItemBanner.getBaseColor` is private; `ItemMonsterPlacer.getEntityIdFromItem` absent (use `getEntityName(stack)`)** — `API_DELTA.md`, A23.
21. **`mcp.MethodsReturnNonnullByDefault` does not exist in 1.8.9** — `fixbatch2.ps1`; `PORTING_LOG.md`, "package-info…".
22. **`Minecraft.getBlockColors/getItemColors` absent → `Item.getColorFromItemStack(stack,0)` + `Block.colorMultiplier(world,pos,pass)`** — `API_DELTA.md`, A15.

### K.2 General Forge

1. **FML bus and Forge bus are the same object in 1.8.9** — `API_DELTA.md`, `## C. Event buses`: "`eventBus = MinecraftForge.EVENT_BUS`".
2. **`FMLNetworkEvent` packets/handlers are public fields (`event.packet`, `event.handler`), not getters; `FMLProxyPacket(PacketBuffer, String)` + `payload()`** — `API_DELTA.md`, A21.
3. **`NetworkRegistry.newEventDrivenChannel`, `FMLEventChannel.sendTo(packet, player)`, `NetHandlerPlayServer.playerEntity`, `ItemHandlerHelper.copyStackWithSize` present** — `API_DELTA.md`, `## B`.
4. **`ConfigElement/Configuration` API present; `GuiConfig(parent, elements, modID, false, false, title)` 6-arg ctor present** — `API_DELTA.md`, `## B`.
5. **`FMLCommonHandler`, `FMLPreInitializationEvent.getAsmData()`, `ASMDataTable`, `NetworkCheckHandler`, `FMLInterModComms.sendRuntimeMessage` present** — `API_DELTA.md`, `## B`.
6. **Build toolchain: ForgeGradle 2.1.3 (warning banner), Gradle 2.7, offline-cache builds** — `ASSUMPTIONS.md`, items 9/11; `build1.log`/`build2.log`.

### K.3 Version-specific (1.10.2 → 1.8.9)

1. **MCP mapping change `snapshot_20161111` → `stable_22`; AT must be re-derived to stable_22 SRG** — `ASSUMPTIONS.md`, item 7; `API_DELTA.md`, `## B`; `STATE.md`, Phase 2.
2. **Only 2 of 6 documented AT method entries change class (`renderer/entity`); 4 field entries verbatim** — `API_DELTA.md`, `## B`; `STATE.md`, Phase 2. (See §P on the "6 vs 7" count.)
3. **`RenderItem.renderModel` moved from `renderer` to `renderer.entity`** — `API_DELTA.md`, A01.
4. **`ProgressManager.step(Class,String...)` takes a `Class`, not a `String`** — `API_DELTA.md`, `## B`; `bulk-rename.ps1`.
5. **`Items`/`Blocks` renamed from uppercase 1.10 constants to lowercase 1.8.9 fields** — `API_DELTA.md`, A09.
6. **Text components (`util.text.*`) replaced by `util.Chat*`/`IChatComponent`** — `API_DELTA.md`, A05.
7. **`I18n` import path differs: `util.text.translation.I18n` → `client.resources.I18n`** — `API_DELTA.md`, A06.

### K.4 Mod-specific

1. **JEI registers no blocks/items/tiles/entities/biomes/dimensions/worldgen/loot/commands; no TESR/ISBRH/IIcon; no sounds.json; no owned GUI containers** — `FEATURE_LEDGER.md`, `## Explicitly absent`.
2. **JEI AT accesses 4 `GuiContainer` fields, 1 `GuiTextField` field, 2 private `RenderItem.renderModel` methods** — `JEI\JEI-1.8.9\src\main\resources\jei_at.cfg`; `API_DELTA.md`, `## B`.
3. **JEI plugin discovery via ASM annotation scan (`AnnotatedInstanceUtil`, `event.getAsmData()`)** — `PORT_PLAN.md`, `## Slice 2` acceptance; `run\logs\latest.log` shows discovery of `VanillaPlugin` + `JEIInternalPlugin`.
4. **`SAVE COMPAT = N/A`: JEI stores only config + search history** — `ASSUMPTIONS.md`, item 5; `STATE.md`, `## Mission parameters`, `SAVE COMPAT`.
5. **Mod ID case-insensitivity on 1.8.9: uppercase `JEI` accepted** — `ASSUMPTIONS.md`, item 6.
6. **Network channel name preserved as `"JEI"`** — `FEATURE_LEDGER.md`, F10.
7. **JEI lifecycle log strings `Starting JEI` / `Finished Starting JEI` used as acceptance markers** — `PORT_PLAN.md`, `## Slice 3` acceptance; confirmed in `run\logs\latest.log`.

---

## M. Repeated Mistakes

1. **Iterative `IChunkProvider` stub completion — 4 separate failing builds for the same anonymous class:** `compile2.log` (`recreateStructures` missing), `compile3.log` (`getLoadedChunkCount` missing), `compile4.log` (`getStrongholdGen` missing). Documented in `PORTING_LOG.md`, `## Tests`: "4-iteration IChunkProvider stub completion (read full interface, then done)." Root cause visible in evidence: the port stubbed the interface method-by-method instead of reading the whole interface first.
2. **Blanket event-getter→field sweep overshot private fields:** `fixbatch2.ps1` replaced `event.getMouseX()`→`event.mouseX`, which then failed in `compile2.log` ("mouseX has private access in BackgroundDrawnEvent"); resolved by keeping getters for that one event (`PORTING_LOG.md`, S4).
3. **Two bad source edits** — `PORTING_LOG.md`, `## Tests`: "2 bad edits (GuiEventHandler mouse-body deletion; VanillaPlugin import removal), both caught immediately and repaired."
4. **Wrongly dropping a required-abstract override** — `PORTING_LOG.md`, `## Tests`: "FakeClientPlayer override wrongly dropped then restored as required-abstract."
5. **Arity/type mismatches repeated across call sites for the same API** (e.g., `getRegistryName` String→ResourceLocation appears in 6 files in `compile1.log`; `getStyle`→`getChatStyle` in 2 files) — suggests per-site fixes rather than one upfront model of the 1.8.9 API.

---

## N. Repeated Solutions

1. **Scripted bulk token replacement as the first-pass strategy** — `PORTING_LOG.md`, header: "2 bulk-rename scripts + 2 fix batches + ~40 individual structural edits." Scripts: `bulk-rename.ps1`, `fixbatch2.ps1`, `fixbatch3.ps1` (all in `evidence/`).
2. **Log-driven fix loop**: each failing compile produces a numbered log (`compile1.log`…`compile5.log`) and a `sum-errors.ps1`-style summary; then a fix batch. Pattern repeated 4 times.
3. **Reusing the PHP/PS1 "find in all `.java`, string-replace, rewrite" helper** — the same `Replace-All` function is redefined in `bulk-rename.ps1`, `fixbatch2.ps1`, and `bulk-rename.ps1`'s `Replace-Word`.
4. **Mechanical renames formalized as an A-code table** — `API_DELTA.md`, `## A` maps each A-code to a concrete replacement, which `bulk-rename.ps1` then encodes; the same mapping recurs in `FEATURE_LEDGER.md` and `PORTING_LOG.md`.
5. **Repeated "compile-verify then treat as done"** for `## D. Remaining slice-time verifications` items (FurnaceRecipes, HoverChecker/GuiUtils, GlStateManager) — `PORTING_LOG.md`, `## Remaining / not done`.

---

## O. Unverified Assumptions

All from `JEI\PORTING\ASSUMPTIONS.md` (heading `# ASSUMPTIONS.md`), which itself says: "All were inferred from the repo / environment on 2026-10-09."

1. "**Source is complete and authoritative.** … the full mod source." (item 1) — verified only internally (file count), not against upstream release.
2. "**Permission.** MIT license text present in-repo; porting with preserved headers/credits complies." (item 2).
3. "**No 1.10.2 runtime baseline; 1.8.9-JEI reference jars withdrawn.** … there is currently NO observed behavioral reference — source is the sole authority." (item 3).
4. "**Display available.** … a headed client launch is expected to work. To be proven by `runClient` reaching the menu." (item 4).
5. "**SAVE COMPAT = N/A.**" (item 5).
6. "**Mod ID case.** … 1.8.9 accepts uppercase IDs." (item 6).
7. "**Target mappings stable_22** … SRG re-derivation of the AT is required." (item 7).
8. "**VersionChecker IMC is best-effort.** … IMC is a no-op/harmless; P2 priority, silent degrade." (item 8).
9. "**Gradle/FG.** Target uses the Gradle 2.7 wrapper … ForgeGradle **2.1** … Repo URLs must be https." (item 9).
10. "**No new dependencies.**" (item 10).
11. "**Build recipe (proven this machine, Phase 0).**" (item 11).

**Additional unverified claims (asserted in docs, no evidence artifact):**

- Feature-level client behavior ("overlay + one recipe + one transfer work" release test) — planned in `PORT_PLAN.md`, `## Slice 7`, not executed.
- MP transfer/cheat correctness — `PORTING_LOG.md`, `## Remaining / not done` says UNVERIFIED.
- "zero javac warnings" — see §P (contradicted by `PORTING_LOG.md` and compile logs).
- `TEST_MATRIX.md` rows marked `untested` but `FEATURE_LEDGER.md` statuses assert "client-verified by user" — the verification method itself is not documented anywhere.

---



################ FILE: lp-tinkers-ae1.md ################
## F. Known Bugs

**NOT STATED.** No bug list exists in either LP doc. The docs intentionally state what is *unverified* rather than buggy (`LP_1.8.9_VERIFICATION_MATRIX.md` §D, lines 84–91).

## G. Previously Solved Problems

- `ForgeDirection` → `EnumFacing` solved in the BC port and available to copy: `LP_1.8.9_PORT_DELTA.md` §1 S1 (lines 47–48): "Your BC port already did this (623 `EnumFacing`, 11 stray `ForgeDirection`). Copy its direction helpers".
- Pipe-layer compatibility already solved by the BC port design: `§3` (lines 154–155): "Because your BC port kept `Pipe` non-generic and `BlockGenericPipe.registerPipe(Class)` intact, LP's pipe hierarchy needs **no architectural change**".
- Receive-filter ASM patch already replaced by a BC hook: `§3` (lines 167–170) and `LP_1.8.9_VERIFICATION_MATRIX.md` §C (line 82): "`IPipeReceiveFilter` added for LP (replaces ASM)".
- Docs explicitly list corrected earlier mistakes: `LP_1.8.9_VERIFICATION_MATRIX.md` §B (C1–C4).

## K. Reusable Technical Knowledge

- **General MC 1.8.9:**
  - `TileEntity.worldObj` is `protected` in 1.8.9; external access must use `getWorld()` (delta §1 S9, lines 109–113; verified in matrix §B C4).
  - No `VertexBuffer` in 1.8.9 (1.9+); `Tessellator.getInstance().getWorldRenderer().begin(...)/endVertex()` + `Tessellator.draw()` (delta §1 S6, lines 87–90; matrix A #12–15).
  - `world.getWorldTime()` is time-of-day; use `getTotalWorldTime()` for intervals (delta §8, line 259; matrix A #26).
  - Model strictness: `"elements":[]` invalid; a model needs either `elements` or `parent`; `parent` resolves under `models/`; UTF-8 BOM rejected; non-square atlas textures rejected; `EnumWorldBlockLayer` cutout needed for transparency (delta §8, lines 254–258).
- **General Forge (1.8.9):**
  - Icons: `Icon`→`TextureAtlasSprite`, `IconRegister`→`TextureMap`, `registerSprite(ResourceLocation)` (delta §1 S2, lines 50–56; matrix A #3–6).
  - Liquids: `LiquidStack`→`FluidStack`, `ITankContainer`→`IFluidHandler` (delta §1 S3, lines 58–62; matrix A #7–8).
  - Networking: `Packet250CustomPayload`/`IPacketHandler` gone → `SimpleNetworkWrapper`/`IMessage`/`IMessageHandler`/`MessageContext` (delta §1 S4, lines 64–71; matrix A #9–10).
  - FML package moves `cpw.mods.fml.*` → `net.minecraftforge.fml.*`; `@ForgeSubscribe`→`@SubscribeEvent`; tick handlers → `TickEvent.*` (delta §1 S5, lines 73–83; matrix A #21–23).
  - `PlayerInteractEvent.Action` still used in 1.8.9; `EnumHand`/`EnumActionResult` are 1.9+ (delta §1 S5, line 81; matrix §B C1).
  - `LanguageRegistry` still present but `@Deprecated` (delta §1 S7, lines 97–99; matrix §B C3).
- **Version-specific (BC-1.8.9 contract):** `Pipe` non-generic; `TileGenericPipe` superset; `IIconProvider.getIcon(int)→TextureAtlasSprite`/`registerIcons(TextureMap)`; new `IPipeReceiveFilter` (matrix §C, lines 72–82).
- **Mod-specific (LP):** 628 Java files, ForgeDirection 103/514, Icon 46, network 147 (126 packets), `cpw.mods.fml` 150/281, GL11 51/460, proxy 49 (delta Appendix A, lines 354–367).

## M. Repeated Mistakes

**NOT STATED / not applicable** — no implementation history. The only retrospective content is the "corrections" list (`LP_1.8.9_VERIFICATION_MATRIX.md` §B, lines 61–68): earlier delta claims about `PlayerInteractEvent.Action`, `Tessellator`, `LanguageRegistry`, and `worldObj` were wrong and are corrected.

## N. Repeated Solutions

- Reuse the BC port's patterns repeatedly: direction helpers (delta §1 S1, line 47), liquid reference (`PipeTransportLiquids`, §1 S3, line 62), networking shell (`BuildCraftNetwork` etc., §1 S4, lines 65–69), metadata→properties + `IStateMapper` (§8, line 105–106; §3, lines 163–164), and "runServer smoke + reobfJar discipline" (§6, line 231; §8, line 261).

## O. Unverified Assumptions

- Every delta row not in matrix §A/§C is explicitly unverified: matrix lines 93–94: "if a claim is not in section A/C with a cited path+symbol, it is **unverified** and must be checked before being implemented."
- §D lists the unverified items (see H).
- Assumed compilation compatibility of unchanged APIs is framed as "verify only": delta §1 S8, line 107: "`ISidedInventory` ... `IInventory` ... and `NBTTagCompound` ... are **source-compatible in 1.8.9** — verify only."
- BC port behavior is assumed available at specific paths, but the audited tree contains only BC README references; the referenced `BuildCraft porting\BuildCraft-1.8.9` tree is outside the audited `lp\` folder.

## F. Known Bugs

`BACKPORT_STATUS.md` §Known Problems (lines 388–402):
- "Armor-slot ghost icons: `getSlotTexture` override deployed, UNVERIFIED — first thing to confirm".
- "Blue-tint flash: blend/rescale leak closed in `DEV.2e4944d`, UNVERIFIED ... no explicit blue-flash confirmation, so it stays open."
- "Knapsack tab needs reopen after equipping: faithful 1.7.10 behavior".
- "Knapsack has no crafting recipe (needs unported `toughRod`; creative only). `key.tarmor` keybind not ported".
- "Still untested: knapsack GUI persistence + death drops; potion-offset alignment; smeltery/tool GUI regression."

## G. Previously Solved Problems

`BACKPORT_STATUS.md` §Testing:
- Round 1 (lines 369–383): knapsack model/icon/huge-hand single root cause (`super.preInit()`), player position (removed 1.7.10 yOffset translate), blue-tint guard.
- Round 2 (lines 339–357): knapsack model FIXED, player position FIXED; blue tint root cause diagnosed.
- Round 4 (lines 307–317): armor-slot ghost icons; root cause "`SlotArmorCopy` dropped the 1.7.10 `getBackgroundIconIndex` override under a WRONG backport note" — fixed by `getSlotTexture` mirroring `ContainerPlayer$1`.
- Build errors fixed via adaptations (`§Investigation` "Adaptations", lines 128–177).

## K. Reusable Technical Knowledge

- **General MC 1.8.9:**
  - `IInventory` extends `IWorldNameable`; `getStackInSlotOnClosing`→`removeStackFromSlot`; `open/closeInventory(EntityPlayer)`; `getInventoryName`→`getName`; add `getDisplayName` (`BACKPORT_STATUS.md` §Investigation, lines 134–138).
  - Slot background: `getSlotTexture` returning `ItemArmor.EMPTY_SLOT_NAMES[armorType]`, mirroring `ContainerPlayer$1`; `GuiContainer.drawSlot` draws it when empty (lines 143–147, 309–316).
  - `new RenderItem()`→`mc.getRenderItem()`; `mc.fontRenderer`→`mc.fontRendererObj` (lines 141–142).
  - GL must go through `GlStateManager` (never raw `GL11`/`GL12`) because 1.8.9 caches GL state (lines 150–164).
  - `drawPlayerOnGui` needs `setRenderShadow(false/true)` + `prevRotationYawHead` save/restore; `RenderManager.instance`→`getRenderManager`; `playerViewY`→`setPlayerViewY`; `yOffset`→`getEyeHeight` (lines 148–149, 162–164).
  - `InventoryEffectRenderer.updateActivePotionEffects` shifts `guiLeft` by exactly +60 with potions active (lines 174–177).
  - Item model registration: `registerItemModels()` via `ModelLoader`, "inventory" variant, JSON carries texture (lines 130–132).
  - `setMaxDurability`→`setMaxDamage` (line 130).
- **General Forge:** Pulsar architecture / pulse registration; `@SidedProxy`; `mcmod.info` multi-entry array (lines 121–124, 208–210).
- **Version-specific (1.7.10→1.8.9):** `func_146097_a(stack,true,false)`→`dropItem(...)`; `getCommandSenderName()`→`getName()` (lines 139–140). Old 1.7.10 `getBackgroundIconIndex`/`func_94602_b` removed (lines 143–147).
- **Mod-specific:** TCon asset domain `tinker`→`tconstruct` but knapsack item texture keeps `tinker` domain (lines 165–167); `item.tconstruct.storage.knapsack.name` (1.7.10) vs `item.tconstruct.knapsack.knapsack.name` (1.8.9) (lines 115–118).

## M. Repeated Mistakes

- **Recreation attempt reverted:** `BACKPORT_STATUS.md` §Investigation Feature 1 (lines 66–67): "First attempt (recreated approach) was fully reverted on user correction — no recreations".
- **Wrong "no 1.8 equivalent" note:** §Testing Round 4 (lines 309–313): "`SlotArmorCopy` dropped the 1.7.10 `getBackgroundIconIndex` override under a WRONG backport note ('no 1.8 equivalent')".
- **Missing `super` call:** §Testing Round 1 (lines 370–375): "`ArmorProxyClient.preInit()` overrode `CommonProxy.preInit()` without `super`".
- **Raw GL copied from 1.7.10:** §Testing Round 3 (lines 322–328): "our ported `drawPlayerOnGui` used raw `GL11`/`OpenGlHelper` calls copied from 1.7.10".
- **GL leak repeated across files:** §Testing Round 2 (lines 346–351) and Round 3 (lines 331–334): the blend/rescale leak class occurred in `AbstractTab` as well as the armor GUI.

## N. Repeated Solutions

- Full `GlStateManager` conversion applied repeatedly (`BACKPORT_STATUS.md` §Testing Round 3, line 334: "all three ported files converted 1:1 to `GlStateManager`").
- Mirroring vanilla 1.8.9 exactly (`ContainerPlayer$1` for slots, `GuiInventory.drawEntityOnScreen` for player rendering) (`§Testing` R3 line 321–328, R4 line 314–316).
- Reusing Mantle's `NetworkWrapper`/`AbstractPacket(Threadsafe)`/`GuiHandler` (`§Investigation`, lines 125–126).
- Keeping 1.7.10 behavior faithful rather than "fixing" it (knapsack reopen, `getPotionOffset` verbatim) (lines 172–177, 353–357).

## O. Unverified Assumptions

- Round-4 ghost icons: "UNVERIFIED — user to confirm" (`BACKPORT_STATUS.md` §Testing, line 316).
- Blue-tint flash: "UNVERIFIED" (`§Testing`, line 352; `§Known Problems`, lines 393–396).
- Round-1 lighting guard: "NOT yet verified — user to confirm" (line 383).
- §Investigation (lines 83–85): "updateSize/setEntitySize omitted (dead in 1.7.10: no callers, commented body; unportable...)" — an inference about dead code.
- §Investigation (line 328–329) module review advisory: "**review**: they reference `SimpleServiceLocator.IC2Proxy`... strip the IC2 calls ... or drop if it is EU-only" (this appears in the LP doc; not TCon).

## F. Known Bugs

- `PORTING_STATUS.md` §Known bugs (line 29): "None yet in the port; the scaffold has no gameplay behaviour."
- `STATE.md` §Known slice-2 rendering deviations (lines 72–75): "quartz glass uses the legacy transparent cube instead of the source's frame renderer; pillar UV rotation is not yet applied; matrix-frame special renderer is not yet added."
- Three client/server crashes recorded and fixed (see G): render recursion, cable faces/connections/hit box, chunk-load stack overflow (`PORTING_LOG.md` lines 101–147).
- Open items `STATE.md` §Blockers (lines 101–110): legal/private-use; client verification user-driven; `mcmod.info` version mismatch; optional integrations stubbed.

## G. Previously Solved Problems

`PORTING_LOG.md`:
- Client crash 3-1 (lines 101–111): `StackOverflowError: Rendering item`; `renderInventoryBlock`→`renderBlockAsItem` recursion; fixed with manual `Tessellator` box.
- Client fix 3-2 (lines 113–131): controller see-through (forced `renderAllFaces`); cable connections stale (live compute); hit box (override `setBlockBoundsBasedOnState`/`getSelectedBoundingBoxFromPool`).
- Client fix 3-3 (lines 133–147): `StackOverflowError` in server tick loop; `TileCableBase.validate()` probing unloaded chunks; guard with `ChunkProvider.chunkExists` + lazy rebuild.
- Smoke harness noise fixed: `PORTING_LOG.md` (lines 46–47): Forge offline version-check `JsonSyntaxException` excluded by prefix; early smoke FAILs traced to exit-code/log checks (`evidence\smoke-20261204-155202.txt` …).
- Quartz placement test failures resolved: `evidence\smoke-20261204-163404.txt`/`163447.txt` FAIL → later PASS (`evidence\smoke-20261204-164108.txt`).

## K. Reusable Technical Knowledge

- **General MC 1.7.10 (from `API_DELTA.md` §A–G):**
  - `Block(Material)`/`Item()` (no id ctors); `Block.blocksList[]`→`Block.blockRegistry`; `Item.itemsList[]`→`Item.itemRegistry` (§A).
  - `world.getBlockId`→`world.getBlock`; `getBlockTileEntity`→`getTileEntity`; `setBlock` takes `Block` (§B).
  - `Icon`→`IIcon`; `IconRegister`→`IIconRegister`; `registerIcons` name unchanged; no JSON model pipeline (§C).
  - `IInventory.getInvName`→`getInventoryName`; `isInvNameLocalized`→`hasCustomInventoryName`; `onInventoryChanged`→`markDirty`; `ISidedInventory.getAccessibleSlotsFromSide`→`getSlotsForFace` (§D).
  - `@NetworkMod`/`IPacketHandler`/`Packet250CustomPayload`/`PacketDispatcher` removed → `SimpleNetworkWrapper`/`IMessage`/`IMessageHandler`; handler runs on Netty thread; no server `addScheduledTask` → tick-drained queue (§E).
  - Tick registration bus split: `FMLCommonHandler.instance().bus()` for `TickEvent`, `MinecraftForge.EVENT_BUS` for world events (§F).
  - `Configuration.getItem/getBlock` removed → `get(category,key,default)`; `WorldGenMinable` ctor now `(Block,int,int,Block)` (§G).
  - Systems that must NOT be invented in 1.7.10: `BlockPos`, `EnumFacing`, `IBlockState`, `IProperty`, `ITickable`, `EnumHand`, JSON blockstates/models, capability handlers (§I).
- **General Forge:** `GameRegistry.registerBlock/registerTileEntity`; `MinecraftForge.setBlockHarvestLevel`; `FMLCorePlugin` manifest (`API_DELTA.md` §A; `ASSUMPTIONS.md` line 14).
- **Version-specific (1.6.4→1.7.10):** the full mechanical mapping in `API_DELTA.md`; `field_82253_i`→`field_146123_n`/`hovered` (§H).
- **Mod-specific (AE1):** four multi-blocks (`blockMulti`, `blockMulti2`, `blockMulti3`, `blockWorld`) with metadata 0–15 (`ARCHITECTURE.md` lines 22–26); asset namespace `appeng` although mod ID is `AppliedEnergistics` (`RENDERING.md` lines 24–26); exact `blockWorld` order 0–9 (`STATE.md` lines 60–62); `blockMultiA` 16-slot order (`PORTING_LOG.md` lines 85–88); controller buffer 10000 ME, drain `6 + cables/16` (`STATE.md` line 83).

## M. Repeated Mistakes

- **Two separate `StackOverflowError` recursion bugs:** rendering recursion (`PORTING_LOG.md` fix 3-1, lines 101–111) and chunk-load recursion (`PORTING_LOG.md` fix 3-3, lines 133–147).
- **Repeated smoke failures on the same hook/log/exit checks:** `smoke-20261204-155202` (4 failures, "log has no unexplained errors (3 hit(s))"), `155836` (2), `160130` (4), then PASS `160313`.
- **Repeated quartz read-back failures:** `smoke-20261204-163317`, `163404`, `163447` all FAIL with the same four "quartz ... placed and read back" lines, then PASS `164108`.
- **Repeated evidence-reference drift:** the same non-existent evidence filenames are cited across `TEST_MATRIX.md` and `FINAL_REPORT.md` (see H).

## N. Repeated Solutions

- Manual `Tessellator` rendering to bypass `renderBlocks`/ISBRH recursion (`PORTING_LOG.md` 3-1).
- Guard neighbour chunk loads with `ChunkProvider.chunkExists` + lazy rebuild (`PORTING_LOG.md` 3-3).
- Live-compute cable connections rather than trusting persisted masks (`PORTING_LOG.md` 3-2).
- One central queued network dispatcher instead of per-packet ad-hoc scheduling (`ARCHITECTURE.md` lines 78–84).
- Reuse `local-maven/` mirror for offline builds (`ASSUMPTIONS.md` §Toolchain; `ARCHITECTURE.md` §Build).

## O. Unverified Assumptions

- All client behavior: `WAITING-USER` (`TEST_MATRIX.md` lines 25–55, 91–99).
- Most ledger rows: 504 of 547 `NOT-STARTED`; 43 `SERVER-VERIFIED` (computed from `FEATURE_LEDGER.md` status column).
- `ASSUMPTIONS.md` §Mission parameters (line 22): confirm exhaustive list; `SAVE COMPAT` "a raw 1.6.4 world is **not** promised to load ... No 1.6.4 test world is available."
- `ASSUMPTIONS.md` (line 10): "Anything not stated by the user was inferred from the repository and is recorded here."
- `STATE.md` line 106–107: "`mcmod.info` says `1.6.2` while the code is 1.6.4-era" — inferred target.
- The two substituted compile-only artifacts (`jsr305`, `authlib`) are assumed API-compatible (`ASSUMPTIONS.md` lines 33–37).



################ FILE: mekanism.md ################
## F. Known Bugs

From `mekanism/PORTING/PORTING_STATUS.md`, heading "Known bugs / issues" (verbatim rows):

| ID | Severity | Summary | Status |
|---|---|---|---|
| P0-1 | crash | client-only `IStateMapper` in `@ObjectHolder` classes | fixed |
| P0-2 | crash | client-only `ModelResourceLocation` in item classes | fixed |
| P0-3 | crash | `cofh.api.energy` missing at runtime | fixed |
| P0-4 | crash | duplicate TE id `ChemicalOxidizer`/`ChemicalInfuser` | fixed |
| P0-5 | crash (client) | non-existent `scala.actors.threadpool.Arrays` import | fixed |
| P0-6 | visual | teleporter block "missingno" (CTM texture case mismatch) | fixed |
| P0-7 | crash (client) | portable teleporter disconnect — NPE in `GuiTeleporter.updateButtons` off-thread | fixed (user-verified) |
| P0-8 | broken | Factory Installer produced an unusable machine (stale client TE) | fixed (user-verified) |
| P0-9 | change | all Dropbox/update/donator/auto-updater code removed (user request) | done |
| RISK-1 | risk | `PartSidedPipe`/`Gas`/`InfuseType` client-only members | monitoring |

Corroborating runtime evidence (not documentation): three crash reports in
`mekanism/Mekanism-1.8.9/run/crash-reports/` show
`java.lang.NoClassDefFoundError: net/minecraft/client/renderer/block/statemap/IStateMapper`
(11:56:18, matches P0-1), `java.lang.NoClassDefFoundError: mekanism/common/tile/TileEntityInductionPort` caused by
`NoClassDefFoundError: mekanism/common/base/IEnergyWrapper` → `ClassNotFoundException: mekanism.common.tile.TileEntityInductionPort`
(12:31:56, matches P0-3), and `java.lang.IllegalArgumentException: Duplicate id: ChemicalOxidizer`
at `mekanism.common.CommonProxy.registerSpecialTileEntities(CommonProxy.java:170)` (12:38:45, matches P0-4).
These crash reports ran `MekanismAll-1.8.9-9.0.1.homebaked.jar` (combined dev jar), whereas
`mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Build", says "`MekanismAll-<ver>.jar` is the combined dev jar and is **not** deployed."

- Possibly-still-latent bug: `mekanism/PORTING/PORTING_LOG.md`, "Open / deferred": PartSidedPipe/Gas/InfuseType client-only members "have **not** crashed the server so far; to be verified."
- Documentation-level defect: `mekanism/PORTING/TEST_MATRIX.md` asserts the asset linter is not written (see §P).

---

## G. Previously Solved Problems

From `mekanism/PORTING/PORTING_LOG.md` (heading → one-line solution):

- **BUILD-1** "offline dependency mirror": added `file://` maven repo `PORTING/localrepo` with MCMultiPart 1.0.9_47 and JEI 2.28.18.186.
- **BUILD-2** "UTF-8 source encoding": `options.encoding = 'UTF-8'`.
- **BUILD-3** "cofh API source-set / runtime packaging": new `cofhapi` source set (`src/cofh/java`) added to `api`+`main` compile and `main.runtimeClasspath`, packed into `jar`.
- **FIX-1** "client-only state mappers in common `@ObjectHolder` classes": moved mapper registration to `ClientProxy`/`GeneratorsClientProxy.registerBlockRenders()`.
- **FIX-2** "client-only model fields in common item classes": moved `ModelResourceLocation` fields + `getWalkieTalkieModel(int)` into `ClientProxy`.
- **FIX-3** "duplicate TileEntity id": removed two duplicate lines from `CommonProxy.registerSpecialTileEntities()`.
- **FIX-4** "obsolete ForgeMultipart auto-download": deleted `etc/core/dependancies.info`.
- **FIX-5** "non-existent `scala.actors.threadpool.Arrays` import": changed to `java.util.Arrays` in `ClientProxy.java` and `common/multipart/ConnectionProperty.java`.
- **FIX-6** "teleporter block rendered as 'missingno'": renamed `Teleporter.png`/`Teleporter-ctm.png` lowercase; built `PORTING/asset-lint.ps1`.
- **FIX-7** "portable teleporter disconnect": scheduled GUI update via `Minecraft.getMinecraft().addScheduledTask(...)`.
- **FIX-8** "Factory Installer produced a dead machine": `shouldRefresh` returns true on stored identity property change + added `TileEntityMessage` sync.
- **FIX-9** "removed all Dropbox/update/donator code": deleted update/cape/donator classes and methods.

Related: `mekanism/PORTING/API_DELTA.md`, "1.7.10 → 1.8.9 mappings already applied by the source (spot-verified)" lists `ForgeDirection→EnumFacing`, `ChunkCoordinates→BlockPos`, `SlotFurnace→SlotFurnaceOutput`, etc.

---

## K. Reusable Technical Knowledge

### General Minecraft 1.8.9
- Networking: world/GUI work must run on the main thread; use `Minecraft.getMinecraft().addScheduledTask(...)`. Cite: `mekanism/PORTING/PORTING_LOG.md`, FIX-7: "follows the 1.8.9 networking rule (no world/GUI work off the main thread)."
- `TileEntity.shouldRefresh` must return true when a stored block-state property (identity) changes, not only when the block changes. Cite: `PORTING_LOG.md`, FIX-8.
- Resource lookup in jars/zips is case-sensitive → asset rename mismatch yields missing textures. Cite: `PORTING_LOG.md`, FIX-6.

### General Forge
- `@ObjectHolder` classes are force-loaded by `ObjectHolderRegistry.findObjectHolders` via `Class.forName(name, true, cl)` during `Loader.preinitializeMods`; any client-only member (field type, `<clinit>`, non-removed method) crashes the server. Cite: `mekanism/PORTING/API_DELTA.md`, "Server path that force-loads mod classes"; corroborated by crash report `crash-2026-11-14_11.56.18-server.txt`.
- FML `SideTransformer`: class annotated `@SideOnly(CLIENT)` loaded on SERVER throws `RuntimeException`; field/method annotated `@SideOnly(CLIENT)` is removed on server. Removing a static field does not clean `<clinit>` → dangling `putstatic` → `NoSuchFieldError`. Cite: `API_DELTA.md`, "FML `SideTransformer` rules (verified in source)".
- ForgeGradle 2.1 `api` source set cannot see `src/main/java` and its output is not on runtime classpath / not in jar. Cite: `ASSUMPTIONS.md` assumption 2; `PORTING_LOG.md` BUILD-3.

### Version-specific (1.7.10 → 1.8.9)
- Mapping table: `ForgeDirection→EnumFacing`, `ChunkCoordinates→BlockPos`, `ISidedInventory(int)→EnumFacing`, `SlotFurnace→SlotFurnaceOutput`, `IIcon/RenderBlocks/ISimpleBlockRenderingHandler` → JSON models + custom state mappers/TESRs, `Tessellator.instance` → `Tessellator.getInstance().getWorldRenderer()`, `cpw.mods.fml.* → net.minecraftforge.fml.*`. Cite: `API_DELTA.md`, "1.7.10 → 1.8.9 mappings already applied by the source (spot-verified)".

### Mod-specific
- Duplicate TE registration existed upstream in two places (`Mekanism.addEntities()` and `CommonProxy.registerSpecialTileEntities()`), hidden on client because `ClientProxy` overrides without `super()`. Cite: `PORTING_LOG.md`, FIX-3.
- CTM names were lowercased in the port but two texture files were missed. Cite: `PORTING_LOG.md`, FIX-6.
- 1.7.10 leftovers in code: `scala.actors.threadpool.Arrays` import. Cite: `PORTING_LOG.md`, FIX-5.
- 1.8.9 Mekanism uses MCMultiPart, not ForgeMultipart. Cite: `PORTING_LOG.md`, FIX-4.

---

## M. Repeated Mistakes

- **Client-only symbols in server-loaded classes** — recurring across P0-1 (IStateMapper), P0-2 (ModelResourceLocation), RISK-1 (PartSidedPipe/Gas/InfuseType). Cite: `PORTING_STATUS.md` "Known bugs / issues"; `FEATURE_LEDGER.md` "Top risks".
- **Duplicate registrations** — P0-4 duplicate TE id; noted "present upstream". Cite: `PORTING_LOG.md`, FIX-3.
- **Un-renamed/leftover 1.7.10 artifacts** — FIX-4 stale ForgeMultipart download, FIX-5 stale scala import, FIX-6 missed case renames. Cite: `PORTING_LOG.md`.
- **Documentation not kept in sync with code** — `TEST_MATRIX.md` says asset linter "not yet written"; `FEATURE_LEDGER.md` A24 still cites `/mk version`; `1.8.9/docs/Development.md` still says 1.7.10. Cite §P/Q.

---

## N. Repeated Solutions

- **Relocate client-only code into client classes** — applied in FIX-1 and FIX-2 and recommended in `API_DELTA.md` ("move the field to a client class instead").
- **Do work on the main/client thread** — FIX-7 (`addScheduledTask`); FIX-8 also adds a `TileEntityMessage` sync so freshly created client TE gets data immediately.
- **Force an explicit re-sync/refresh on state change** — FIX-8 `shouldRefresh` + message.
- **Delete/disable stale external machinery** — FIX-4 (dependancies.info) and FIX-9 (Dropbox/updater).
- **Offline local maven repo + `--offline`** — BUILD-1, reused in `BUILD_AND_DEPLOY.md` "Environment".
- **Automated lint/scan to catch a class of bug** — FIX-6 built `asset-lint.ps1`; `BUILD_AND_DEPLOY.md` "Reobfuscation / jar verification" uses `javap` + jar scan.

---

## O. Unverified Assumptions

- `mekanism/PORTING/ASSUMPTIONS.md`, assumption 4: "Upstream 1.8.9 shares the same bugs (checked against GitHub `1.8.9` branch); they are genuine port defects, not local corruption." → no evidence artifact cited.
- `ASSUMPTIONS.md`, assumption 1: Forge `11.15.1.2318` "is cached locally" and matches the Prism runtime — asserted, no lockfile/hash cited.
- `ASSUMPTIONS.md`, assumption 2: FG 2.1.3 `api` output not runtime/shipped — described as "Verified from the FG bytecode and empirically", evidence not in doc set.
- `mekanism/PORTING/PORTING_LOG.md`, "Open / deferred": PartSidedPipe/Gas/InfuseType "have **not** crashed the server so far; to be verified" → explicitly unverified.
- `mekanism/PORTING/FEATURE_LEDGER.md` may claim `verify` strategy, but A6/A9/A10/A11–A31 status "unknown" → not verified; `TEST_MATRIX.md` marks them `TODO`.
- `mekanism/PORTING/ASSUMPTIONS.md`, "SAVE COMPAT": "no requirement to load 1.7.10 worlds; registry names/NBT preserved regardless" — asserted from "brief", no test cited.
- `mekanism/PORTING/TEST_MATRIX.md`, A24 commands marked `AUTO (smoke)` — the smoke test only drives `mk`/`mk help`/`mk debug`/`time query gametime` (`BUILD_AND_DEPLOY.md` "Smoke test"); full command coverage is not evidenced.

---



################ FILE: offhand-189fix.md ################
## F. Known Bugs

- **Invisible death drops until relog** — `offhand/FEATURES.md` §Known transients: "One-off invisible death drops until relog (2026-09-27); vanished, no mechanism found, no code changed. Reopen with evidence if it resurfaces." Elaborated: `offhand/PORTING_LOG.md` §M4 "BUG REPORT (2026-09-27): death drops (main AND offhand) invisible until quit+rejoin." Resolved: "BUG CLOSED as transient".
- **M5 first-person renders nothing; third-person misplaced** — `offhand/PORTING_LOG.md` §M5 multiple entries; third-person later "FIXED (user-confirmed)" and both hands later render in FPV, with residual tuning ("Offhand too high/flat vs 1.9").
- **Startup MixinApplyError — wrong field** — `offhand/PORTING_LOG.md` §M5: "itemToRender accessor used field_78450_g (equippedItemSlot, int), correct is field_78453_b". Fixed in `2F3A5BCE`.
- **M2 crash `IllegalClassLoadError`** — `offhand/PORTING_LOG.md` §M2 (mixin package covered whole mod package). Fixed.
- **M2 refmap rejected by CleanMix** — `offhand/PORTING_LOG.md` §M2: "Invalid REFMAP JSON ... Expected a string but was BEGIN_OBJECT". Fixed by refmap deletion.
- **Crash without MixinBooter** — `offhand/PORTING_LOG.md` §M2: "ClassCastException: InventoryPlayer cannot be cast to OffhandInventoryAccess". Mitigated by hard dep.
- **Two startup crashes from mixin extending its own target** — `offhand/PORTING_LOG.md` §M5: "Two startup crashes fixed along the way (mixin must never extend its own target)."

## G. Previously Solved Problems

- **M2 persistence proof** — writeToNBT/readFromNBT round-trip proven through real playerdata `.dat`; fresh world starts empty (`offhand/PORTING_LOG.md` §M2).
- **M2 death drop / dep-gate** — "Death-drop VERIFIED by user"; "Dep-gate VERIFIED by user ... missing-dependency screen naming mixinbooter, no crash" (`offhand/PORTING_LOG.md` §M2).
- **M3 swap** — "Swap VERIFIED by user: different items visibly exchange on F in both directions → packet path, server rotate, AND container-tick sync-back all proven" (`offhand/PORTING_LOG.md` §M3).
- **M4 slot placement** — "M4 GUI placement VERIFIED by user ... 'exactly like 1.9'" (`offhand/PORTING_LOG.md` §M4).
- **@Invoker superclass failure** — solved via `MixinContainer` + `OffhandContainerAccess` interface forwarder (`offhand/PORTING_LOG.md` §M4; `offhand/ARCHITECTURE.md` §1.8.9 adaptations).
- **Refmap rejection / build recipe** — solved via SRG-direct refmap-less mixins (`offhand/PORTING_LOG.md` §M2; `offhand/DEPENDENCIES.md`).
- **M5 third-person placement** — "third-person FIXED (user-confirmed) via the mirrored vanilla 1.8.9 chain + pre-angles heldItemLeft=1" (`offhand/PORTING_LOG.md` §M5).

## K. Reusable Technical Knowledge

**General MC 1.8.9:**
- `ContainerPlayer` derives armor slots from `getSizeInventory()-1-k` (`offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M2).
- 1.8.9 `InventoryPlayer`: `mainInventory[36]+armorInventory[4]`, size 40, NBT slots 0-35 / 100-103 (`offhand/PORTING_LOG.md` §M1).
- 1.8.9 `ContainerPlayer` slot layout (`offhand/PORTING_LOG.md` §M1).
- 1.8.9 jar LACKS `empty_armor_slot_shield` sprite (`offhand/PORTING_LOG.md` §M4; `offhand/RENDERING.md` §M4).
- 1.8.9 `ContainerPlayer.transferStackInSlot` generic else (merge 9..45) (`offhand/PORTING_LOG.md` §M4).
- `Container.detectAndSendChanges` generic; `addSlotToContainer=func_75146_a` (`offhand/PORTING_LOG.md` §M4).

**General Forge / Mixin / Toolchain:**
- FG 2.1 reobf converts vanilla code refs to SRG; annotation strings survive reobf (`offhand/PORTING_LOG.md` §M2).
- No annotation processor on Gradle 2.7; CleanMix 0.7.2 rejects classic-format refmaps (`offhand/build.gradle` comment; `offhand/PORTING_LOG.md` §M2).
- `@Invoker`/`@Accessor` only resolve members declared in the target class; superclass members require another mixin + interface (`offhand/ARCHITECTURE.md`; `offhand/PORTING_LOG.md` §M4).
- A mixin must never extend its own target; may extend target's superclass (`offhand/ARCHITECTURE.md`).
- MixinBooter discovers a jar via manifest `MixinConfigs`; hard dep `required-after:mixinbooter` yields clean missing-dep screen (`offhand/PORTING_LOG.md` §M2; `offhand/ARCHITECTURE.md`).
- MixinBooter 11.17 uses CleanMix 0.7.2; config supports a `"client"` side section (`offhand/MixinBooter-main/README.md`; `offhand/PORTING_LOG.md` §M4).

**Version-specific (1.9):**
- 1.9 offhand is `ItemStack[1]` `field_184439_c`; NBT `(byte)(k+150)` = unsigned 150 = byte -106 (`offhand/PORTING_LOG.md` §M2).
- 1.9 `getSizeInventory=41` unified index (main 0-35, armor 36-39, offhand 40) (`offhand/PORTING_LOG.md` §M2; `offhand/ARCHITECTURE.md`).
- 1.9 `ContainerPlayer` appends `new Slot(playerInventory, 40, 77, 62)` idx 45 with `getSlotTexture()="minecraft:items/empty_armor_slot_shield"` (`offhand/PORTING_LOG.md` §M4).
- 1.9 swap key: `new KeyBinding("key.swapHands", 33, "key.categories.inventory")`, C07 `SWAP_HELD_ITEMS` (`offhand/PORTING_LOG.md` §M3).
- 1.9 `container index 45`, NBT slot 150 (`offhand/ARCHITECTURE.md` §intro).

**Mod-specific:** concrete SRG target names (`func_70442_a`, `func_70443_b`, `func_70436_m`, `func_70455_b`, `func_174888_l`, `field_70458_d`) (`offhand/PORTING_LOG.md` §M2).

**Upstream MixinBooter (vendored) knowledge:**
- MixinBooter works 1.8–1.12.2 on one build; 11.0 built on CleanMix (`offhand/MixinBooter-main/README.md`).
- As of 11.0, early/late divide removed; `IEarly`/`ILateMixinLoaders` deprecated (`offhand/MixinBooter-main/README.md`).
- Manifest `MixinConfigs` and `MixinConnector` registration; `ModDiscoverer.isModPresent` (`offhand/MixinBooter-main/README.md`).
- 11.17 fix: dev classpath mixin jars hidden from mod discovery (`offhand/MixinBooter-main/CHANGELOG.md` §[11.17]).

## M. Repeated Mistakes

- **Mixin extending its own target** caused startup crashes, noted as recurring ("Two startup crashes fixed along the way") (`offhand/PORTING_LOG.md` §M5).
- **Failed first-person render attempts** across many probe builds (`E2F92373`, `E4A10F52`, `7145A44F`, `B22B037C`, `54E1FED6`, `2F3A5BCE`, `B9A77DB7`, `C0B6BE28`, `BFF072BE`, `5ADBB87D`, `20521391`) before a working approach (`offhand/PORTING_LOG.md` §M5).
- **Vacuous diagnostic control** — "the control was vacuous, zero CONTEXT info" (main hand empty during test) (`offhand/PORTING_LOG.md` §M5).
- **Wrong field id** — `field_78450_g` vs `field_78453_b` (`offhand/PORTING_LOG.md` §M5).
- **Refmap approach attempted before SRG-direct** (`offhand/PORTING_LOG.md` §M2 Failure 2).

## N. Repeated Solutions

- **Interface + forwarder pattern** used for superclass-member access (`OffhandInventoryAccess`, `OffhandContainerAccess`, `OffhandGuiAccess`) (`offhand/PORTING_LOG.md` §M2, §M4, §M5).
- **SRG-direct, refmap-less mixins with `remap=false`** reused throughout (`offhand/PORTING_LOG.md` §M2).
- **TEMP probe → verify → remove before commit** pattern applied M2/M3/M5 (`offhand/PORTING_LOG.md` §M2, §M3, §M5).
- **Hash-matched Prism copy, "no Gradle between verify/copy"** deploy discipline (`offhand/PORTING_LOG.md` §M2–M5).
- **Mirroring vanilla 1.8.9 chains** (third-person render fixed by mirrored right-hand chain) (`offhand/PORTING_LOG.md` §M5).
- **One change at a time** — "transplant prepared but HELD ... (one change at a time)" (`offhand/PORTING_LOG.md` §M5).

## O. Unverified Assumptions

- **M2 1.9 hypotheses** — `offhand/PORTING_LOG.md` §M1: "1.9 authority: PENDING. Hypotheses (unverified, do not implement from): H1/H2/H3". Later marked CONFIRMED in §M2.
- **Clone (copyInventory) acceptance** — `offhand/PORTING_LOG.md` §M2: "accepted on code-equivalence to 1.9 primary source ... Direct runtime line pending".
- **Refmap field entry "load-bearing"** — `offhand/PORTING_LOG.md` §M2 item 2 (annotation-based claim about refmap necessity), later rendered moot by refmap deletion.
- **"silent-skip suspicion unproven"** for extends-clause, yet pattern eliminated anyway (`offhand/PORTING_LOG.md` §M5).
- **Death drop invisible cause** — "no mechanism found by inspection" (`offhand/PORTING_LOG.md` §M4).

## F. Known Bugs

- **Original bug (fixed): world-join main-menu flash** — `1.8.9fix/README.md`; `1.8.9fix/docs/INVESTIGATION.md` §1.
- **Potion-shift displacement** — `1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior: vanilla "shifts `guiLeft` to centered + 60".
- **Enchanted held-item dark seams + transparency gaps** — `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 entries; unresolved at object level and ultimately the feature removed (`1.8.9fix/docs/CHANGELOG.md`: "dark-seamVs-gap trade proved unresolvable inside baked quads").
- **Residual held gaps also present without mod** — `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — CLOSED: "mod-removed baseline ... shows the same flickering gaps — pre-existing pipeline look, not our regression".
- **StartupQuery-abort deviation** — `1.8.9fix/docs/INVESTIGATION.md` §7 Edge cases; `1.8.9fix/docs/CHECKPOINTS.md` §FEASIBILITY CHECKPOINT "Potential regressions".
- **GuiNotification-during-launch keeps vanilla flash** — same sources.

## G. Previously Solved Problems

- **World-join flash** — solved via `GuiOpenEvent` cancellation/swap (`1.8.9fix/docs/INVESTIGATION.md` §7; `1.8.9fix/docs/TESTING.md` "really fixed it").
- **Held selection UI after cancel-only** — solved by v2 hold screen, necessity case documented (`1.8.9fix/docs/INVESTIGATION.md` §9).
- **Potion-shift backport mechanics** — solved via `InitGuiEvent.Post` + `ClientTickEvent END` + reflection, no ASM (`1.8.9fix/docs/ARCHITECTURE.md` §Why no ASM).
- **Coremod production deobf issue** — "transformers run before FML's runtime deobfuscation ... Namespace handling rewritten (MCP/SRG/obfuscated...)" (`1.8.9fix/docs/CHANGELOG.md`) — now removed feature.
- **v3 sign error (held-item)** — "v3's brown bow bands diagnosed — Y fin recess pointed OUTWARD (solid-side sign flip)" fixed in v4 (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — v4).

## K. Reusable Technical Knowledge

**General MC 1.8.9:**
- `Minecraft.displayGuiScreen(null)` substitutes a fresh `GuiMainMenu` when `theWorld == null` (`Minecraft.java:962-965`) (`1.8.9fix/docs/INVESTIGATION.md` §1).
- SP join calls `displayGuiScreen(null)` twice while world null (`GuiSelectWorld.java:182`, `GuiCreateWorld.java:214`, `launchIntegratedServer:2335`) (`1.8.9fix/docs/INVESTIGATION.md` §1–§3).
- `launchIntegratedServer` has a blocking `while (!serverIsInRunLoop())` with `Thread.sleep(200)` on the client thread (`Minecraft.java:2306-2333`) (`1.8.9fix/docs/INVESTIGATION.md` §2).
- `GuiConnecting` never touches `currentScreen` (`GuiConnecting.java:33-49`) (`1.8.9fix/docs/INVESTIGATION.md` §4).
- `GuiScreen.mouseClicked` fires `ActionPerformedEvent` only for `GuiButton`s; world-list double-click bypasses it (`GuiSelectWorld.java:290`) (`1.8.9fix/docs/INVESTIGATION.md` §7; `1.8.9fix/docs/CHECKPOINTS.md` baseline).
- `InventoryEffectRenderer.updateActivePotionEffects` unconditionally shifts `guiLeft` to centered +60; only `GuiInventory` and `GuiContainerCreative` extend it (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior).
- 1.8.9 (both 1855 and 2318) has no `PotionShiftEvent` (`1.8.9fix/docs/ARCHITECTURE.md`; `1.8.9fix/docs/CHANGELOG.md`).
- Vanilla code identical between Forge 1855 and 2318; only Forge patches differ (`1.8.9fix/docs/INVESTIGATION.md` §intro).

**General Forge / events:**
- `GuiOpenEvent` is `@Cancelable`, fires post null-substitution but before `old.onGuiClosed()` / `currentScreen` assignment (`Minecraft.java:971-988`) (`1.8.9fix/docs/ARCHITECTURE.md` §Why no ASM; `1.8.9fix/docs/INVESTIGATION.md` §7).
- `InitGuiEvent.Post` + `TickEvent.ClientTickEvent END` ordering relative to `GuiScreen.updateScreen()` (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior).
- `ObfuscationReflectionHelper` field names (`guiLeft`/`field_147003_i`, `xSize`/`field_146999_f`, `searchField`/`field_147062_A`) (`1.8.9fix/docs/ARCHITECTURE.md` §Why no ASM).
- Coremod transformers run before FML runtime deobfuscation (`1.8.9fix/docs/CHANGELOG.md`) — relevant if coremods are ever reintroduced.

**Version/mod-specific (held-item, now removed but documented):**
- 1.8.9–1.12.2 bow is a generated model (`bow.json` `builtin/generated`) (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — bow-lines).
- Forge 1.12.x rewrote `ItemLayerModel` (merged strips, NO positional eps, remap) (`1.8.9fix/docs/CHECKPOINTS.md`).
- Epsilon overlaps ~0.01px at 854×480; depth clamp caused coplanar z-fight flicker (`1.8.9fix/docs/CHECKPOINTS.md`).
- MixinExtras/ModelFix fixes transparency GAPS not dark lines (`1.8.9fix/docs/CHECKPOINTS.md`).
- FML handshake is multi-tick (production log) (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — v2; `1.8.9fix/docs/INVESTIGATION.md` §9).
- `menu.loadingLevel` = "Loading world"; `getIntegratedServer()` public (`Minecraft.java:2892`) (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — v2).

## M. Repeated Mistakes

- **Held-item fix regression cycle** — v1→v9, "each seal bought a new artifact" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — v7-minimal: "the full-bake replacement (v1-v6) was over-broad and each seal bought a new artifact").
- **Depth clamp theory error** — "the depth clamp built on that theory caused coplanar z-fight flicker and was reverted (lesson logged)" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — bow-lines).
- **v3 sign error** — outward fin recess (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — v4).
- **Dead delegate name** — "fixed dead delegate name buildSideQuadSized -> buildSideQuad (never resolved at runtime)" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — gap-seal follow-up).
- **Wrong seal size for the phenomenon** — "v2's 0.008 seal was sized for the wrong phenomenon" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — gap-seal v3).
- **"coplanar = safe" theory disproven by v4 shimmer** (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — thinking turn).
- **Prior transforms reverted one by one** (tint restore, cull flip, face remap, depth clamp) (`1.8.9fix/docs/CHECKPOINTS.md`; `1.8.9fix/docs/CHANGELOG.md`).

## N. Repeated Solutions

- **One cancellable `GuiOpenEvent` guard** for the join fix (reused across v1/v2) (`1.8.9fix/docs/CHANGELOG.md`; `1.8.9fix/docs/ARCHITECTURE.md`).
- **WeakHashMap "seen menus" identity set** to distinguish transient vs legitimate opens (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior; `1.8.9fix/docs/INVESTIGATION.md` §7).
- **Production-log evidence** to establish multi-tick window and flows (`1.8.9fix/docs/INVESTIGATION.md` §9; `1.8.9fix/docs/CHECKPOINTS.md`).
- **A/B mod-removed baseline** at identical angles to separate regression from pre-existing (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18; §2026-09-19 — CLOSED).
- **Offline harness (BakeTest/TxTest) + triple-namespace verification** for the coremod (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18).
- **Source-level review where in-game can't run** (`1.8.9fix/docs/TESTING.md` §Automation limits).

## O. Unverified Assumptions

- **Double-click join covered "by design"** but T3 unrun (`1.8.9fix/docs/TESTING.md` §T3; `1.8.9fix/docs/INVESTIGATION.md` §7).
- **Disconnect/failure paths "verified by construction + branch audit"** (`1.8.9fix/docs/TESTING.md` §Recorded live results v2 notes).
- **No known vanilla/Forge case of mod-opened fresh menus over select screens** (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — final; §FEASIBILITY CHECKPOINT).
- **Potion-shift correct by mirroring 1.9 cancel semantics** while untested live (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior; `1.8.9fix/docs/CHECKPOINTS.md`).
- **Held-item theories** (filter band, dark fringe, wall shading) marked unproven (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — thinking turn).



################ FILE: openblocks.md ################
## F. Known Bugs

`openblocks\OpenBlocks-1.8.9\docs\KNOWN_ISSUES.md` → title `# Known Issues` (single table; statuses quoted):

| # | Description | Status |
|---|---|---|
| 1 | "`OpenBlocks-1.12.X/OpenModsLib/` submodule is empty; lib source lives in sibling `OpenModsLib-1.12.X/`" | "Closed 2026-09-12" |
| 2 | "No 1.8.9 Gradle scaffold exists" | "Closed 2026-09-12" |
| 3 | "Uncertain 1.8.9 MCP names" | "Closed" |
| 4 | "TPP body rotation via `RenderLivingEvent` (was INFERRED)" | "Closed — user confirmed FIXED 2026-09-11" |
| 5 | "Glide distance shorter than 1.12.2 in rain/snow" | "Closed — user confirmed 2026-09-12" |
| 6 | "Item models didn't bake: our JSONs inherited 1.12.2's `"parent": "item/generated"`, a file that doesn't exist in 1.8.9 vanilla …" | "Closed — user confirmed TPP identical to 1.12.2 on 2026-09-12" |
| 7 | "Inventory paper doll swings left/right every frame while glider deployed (tilt itself correct)" | "Closed — user verified FIXED 2026-09-18 ("it worked")" |
| 8 | "Modded GUIs (Vacuum Hopper, Auto Anvil, Auto Enchantment Table) background way darker than vanilla Chest/Crafting" | "FIXED 2026-10-29 — rebuild deployed" |

Additional bugs are recorded only inside `PORTING_LOG.md` fix-loop entries (no standalone bug row), e.g. tank invisible block, item-fluid hotbar crash, hopper untextured nozzles, sponge init crash. Those are enumerated in G.

---

## G. Previously Solved Problems

All from `PORTING_LOG.md` (each heading cited; root causes are as the doc states, not independently verified here):

| Problem | Recorded fix | Source |
|---|---|---|
| Item models missing; TPP body broken | 1.8.9 model registry timing + variant form + empty-JSON restrictions; body rotation conjugated into `RenderLivingEvent.Pre` | `## 2026-09-11 — Feature: Hang Glider (fix loop 1 …)` |
| Item models still missing; registry contents correct | Reflection dump; then root cause found: `"parent": "item/generated"` absent in 1.8.9; fix to `"parent": "builtin/generated"` | `## 2026-09-11 — Feature: Hang Glider (fix loop 3 …)`, `## 2026-09-12 — Feature: Hang Glider (ROOT CAUSE FOUND + fixed, probes removed)` |
| Held-item scale wrong (FPP/TPP) | Add `display` block; iterative TPP convergence; final thirdperson = vanilla redstone verbatim | `## 2026-09-12 — Feature: Hang Glider (inventory fixed, held-item scale wrong)` … `## 2026-09-12 — Feature: Hang Glider (TPP CONFIRMED identical, redstone wins)` |
| Deployed glider hidden in GUI (deviation) | `GliderItemModel` smart + perspective-aware wrapper at `ModelBakeEvent` | `## 2026-09-12 — Feature: Hang Glider (GUI deviation fix: perspective-aware model)` |
| Survival hand-hiding mismatch | Player-scoped `getGliderFor(thePlayer)` instead of stack identity scan | `## 2026-09-12 — Feature: Hang Glider (post-completion fix — survival hand-hiding)` |
| Inventory doll jitter | Partial-1.0 for doll renders + match SRG `func_147046_a` as well as MCP name | `## 2026-09-18 — Feature: Hang Glider (post-completion fix — inventory doll jitter…)`, `## 2026-09-18 — Feature: Hang Glider (doll ROOT CAUSE FOUND via DOLLTRACE + fixed)` |
| Tank placed invisible | `BlockContainer.getRenderType()` = -1; override to 3 (MODEL) | `## 2026-09-12 — Feature: Tank (fix loop 1 — invisible block, ROOT CAUSE FOUND)` |
| Tank frames don't connect / empty icon / wrong sound | `TankFrameModel` smart model; `TankItemModel`; silent fills | `## 2026-09-12 — Feature: Tank (fix loop 2 …)` |
| Item-fluid hotbar crash | Missing 5th `PADDING_1B` ITEM vertex element; pad via `getElementCount()` | `## 2026-09-12 — Feature: Tank (fix loop 3 — item-fluid hotbar crash, ROOT CAUSE FOUND)` |
| Wrong edge pieces | Split wrong file; rebuilt edge geometry from axis files | `## 2026-09-12 — Feature: Tank (fix loop 4 — wrong edge pieces, ROOT CAUSE FOUND)` |
| Item icon half-empty | Reversed NORTH winding | `## 2026-09-12 — Feature: Tank (fix loop 5 — item icon half-empty, ROOT CAUSE FOUND)` |
| Tank survival drops empty | `harvestBlock` stash of live TE NBT + `getDrops` prefers stash | `## 2026-09-12 — Feature: Tank (fix loop 6 — survival drops + sound removal)` |
| Shower missing-texture cube | Blockstate must enumerate facing × powered (8) | `## 2026-09-12 — Feature: XP Drain + XP Shower (fix loop 1 …)` |
| Held block TPP invisible/wrong | Delete custom `HeldBlockPerspective`; use verbatim vanilla block-item `display` | `## 2026-09-12 — Feature: XP Drain + XP Shower (fix loop 3 — held invisible + shower hitbox)` |
| Shower pass-through + hitbox miss | `addCollisionBoxesToList` `.offset(pos)`; `setBlockBoundsBasedOnState` | `## 2026-09-12 — Feature: XP Drain + XP Shower (fix loop 4 — shower solid + selectable)` |
| Auto Enchant GUI resets + tank not drained | `ClientProxy.getServerWorld` resolving via FML | `## 2026-09-12 — Feature: Auto Enchantment Table (fix loop 1 — RPC world lookup)` |
| Hopper untextured nozzles | Stitch lazily-baked sprites at `TextureStitchEvent.Pre` | `## 2026-09-12 — Feature: Vacuum Hopper (fix loop 1 …)` |
| Hopper tab preview regression / nozzles missing in-tab | Dispatcher order: lookup plain state, extend, unwrap smart, render | `## 2026-09-12 — Feature: Vacuum Hopper (fix loop 2 …)`, `(fix loop 3 …)` |
| White nozzle edges / anvil fringes | Nearest-opaque colour bleed, alpha preserved | `## 2026-09-12 — Feature: Vacuum Hopper (fix loop 4 — white nozzle edges, ROOT CAUSE FOUND)`, `## 2026-09-12 — Feature: Auto Anvil (post-completion fix — white edge fringes)` |
| Fan render path | Switched to 1.8.X Techne/TESR approach (user-authorized exception) | `## 2026-09-13 — Feature: Fan (fix loop 1 — render path replaced with 1.8.X approach)` |
| Fan break particles | Add blockstate + particle-only model | `## 2026-09-13 — Feature: Fan (fix loop 2 — break particles, ROOT CAUSE FOUND)` |
| Fan dropped item micro-sized | Remove TEISR registration; standard item path | `## 2026-09-13 — Feature: Fan (fix loop 3 — micro-sized dropped item, ROOT CAUSE FOUND)` |
| Fan texture repaint | Java ImageIO repaint | `## 2026-09-13 — Feature: Fan (fix loop 4 — 1.12.2-style repaint of the Techne texture)` |
| Fan held-TPP orientation/size | 1.12.2-verbatim TPP then rotation tweak then scale 0.375→1.5 | `## 2026-09-13 — Feature: Fan (fix loop 5/6/7 …)` |
| Last Stand only shows max-level book | Override `displayAllReleventItems` (vanilla typo) + `EnchantmentUtils.addAllBooks` | `## 2026-09-13 — Feature: Last Stand (fix loop 1 — book listing, ROOT CAUSE FOUND)` |
| Sponge init crash | `addShapelessRecipe` accepts ItemStack/Item/Block only, not ore-dict strings | `## 2026-09-19 — Feature: Sponge (fix loop 1 — init crash, ROOT CAUSE FOUND)` |

---

## K. Reusable Technical Knowledge

### General Minecraft 1.8.9

- Item models register in preInit because the first bake runs in `Minecraft.startGame` before mod `init()` (`ARCHITECTURE.md` → `### Hang Glider`, fix-loop 1 item 1).
- `models/item/generated.json` does not exist in 1.8.9 vanilla; 1.8.9 items use `"parent": "builtin/generated"`; 515 item JSONs in the client jar, no generated/handheld files (`PORTING_LOG.md` → `## 2026-09-12 — Feature: Hang Glider (ROOT CAUSE FOUND + fixed, probes removed)`).
- `block/block` parent does not exist in 1.8.9 (`ARCHITECTURE.md` → `### Auto Anvil`).
- Blockstates resolve `model` under `models/block/` — useless for item variants (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (fix loop 3 — bake forensics…)`).
- `BlockContainer.getRenderType()` returns -1 (INVISIBLE) (`ARCHITECTURE.md` → `### Tank`; `PORTING_LOG.md` → Tank fix loop 1).
- 1.8.9 ITEM vertex format has a 5th `PADDING_1B` element (`ARCHITECTURE.md` → `### Tank`; `PORTING_LOG.md` → Tank fix loop 3).
- `addCollisionBoxesToList` adds `getCollisionBoundingBox` directly with no offset; `collisionRayTrace` uses min/max fields via `setBlockBoundsBasedOnState` (`PORTING_LOG.md` → XP fix loop 4).
- `addShapelessRecipe` accepts ItemStack/Item/Block only — no ore-dict strings (`PORTING_LOG.md` → Sponge fix loop 1; `ARCHITECTURE.md` → `### Sponge`).
- `EnumHand`, off-hand, `IItemPropertyGetter`, `IStateItem`, `MovementInputUpdateEvent`, `CommandBase.convertArgToBlockState`, fluid capabilities, `Rarity`, `getArmorInventoryList`, `isInCreativeTab`, `ITextureAtlasSprite.setTexture`, `ISmartItemModel.getFormat` are all absent in 1.8.9 (`ARCHITECTURE.md` multiple feature sections).
- No `SoundEvent` registry pre-1.9 — use string ids + `sounds.json` (`ARCHITECTURE.md` → Anvil/Elevator/Slimalyzer).
- Vanilla flat items (redstone/paper) share one display block: thirdperson rot [-90,0,0]/trans [0,1,-3]/scale 0.55 (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → redstone entry).
- Vanilla 1.8.9 ships no blockstate/block model for chests (render type 2 skips the static pass) (`PORTING_LOG.md` → Fan fix loop 2).
- Production stack frames carry SRG names, not MCP names (e.g., `drawEntityOnScreen` = `func_147046_a`) (`PORTING_LOG.md` → doll ROOT CAUSE; `ARCHITECTURE.md` → `### Hang Glider`).
- `Minecraft.timer` is private; `MinecraftForgeClient.getRenderPartialTicks()` absent; partial ticks captured via `RenderTickEvent` (`ARCHITECTURE.md` → `### Hang Glider`).
- Vanilla 1.8.9 misspells `displayAllReleventItems` (fixed in 1.9+) and `LivingHurtEvent.ammount` (field typo) (`ARCHITECTURE.md` → `### Last Stand enchantment`).
- Creative tabs list exactly one (max-level) book per enchantment (`ARCHITECTURE.md` → `### Last Stand enchantment`; `PORTING_LOG.md` → Last Stand fix loop 1).

### General Forge

- Forge's `ModelBakery.java.patch` strips `#.*` before mapping to `domain:item/path`, so plain and MRL variant strings hit the same file (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (bake mechanism VERIFIED …)`).
- 1.12.2 wraps every display transform in `blockCenterToCorner` (half-block frame shift) absent in 1.8.9, so 1.12.2 display numbers cannot transfer literally (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → generated-TPP rejected).
- Lazily-baked model textures (via `ModelLoaderRegistry`) bypass the blockstate bake and are never stitched → stitch at `TextureStitchEvent.Pre` (`ARCHITECTURE.md` → `### Vacuum Hopper`; `PORTING_LOG.md` → Hopper fix loop 1).
- `RenderLivingEvent.Pre` fires at the START of 1.8.9 `doRender` (pre-push, world origin) (`ARCHITECTURE.md` → `### Hang Glider`).
- On an integrated server, `@SidedProxy` picks the client proxy (server branch must resolve world via FML like the server proxy) (`PORTING_LOG.md` → Auto Enchant fix loop 1).
- `registerTESRItemStack` renders under the item path's GL matrix (drops get 0.5 entity scale + default GROUND transform) → micro-sized items (`ARCHITECTURE.md` → `### Fan`; `PORTING_LOG.md` → Fan fix loop 3).

### Version-specific (1.8.9 vs 1.12.2 / 1.9+)

- `DS`/1.9+ APIs unavailable (enumerated above); ID-based enchantment maps (`Map<Integer,Integer>`) replace object maps (`ARCHITECTURE.md` → `### Auto Anvil`).
- `FastTESR` exists with `(…, WorldRenderer)` signature (`ARCHITECTURE.md` → `### Tank`).
- 1.8.9 `Facing`/vanilla-style rotation patterns adopted for anvil/shower/elevator (`ARCHITECTURE.md` → corresponding sections).
- 1.8.9 runtime used for ground truth = Forge 11.15.1.2318; build target = 1722 (`ARCHITECTURE.md` → `### Hang Glider` note; `PORTING_LOG.md` → fix loop 4 additive). "we BUILD against 1722".

### Mod-specific (OpenBlocks/OpenModsLib)

- OpenBlocks consumes OpenModsLib; the 1.8.9 project chose per-feature local equivalents instead of a lib port (`ARCHITECTURE.md`; `KNOWN_ISSUES.md` #1).
- Lib concept notes: blocks use `OpenBlock`/`OpenTileEntity`; rotation via `setRotation`/`setFlag1`/`setFlag2` with `sync()`; networking via `NetworkedTileEntity` + `addSyncedObject()` + `sync()`; GUI via `BaseGuiContainer` + `panel` components (`openblocks\OpenModsLib-1.12.X\etc\notes.txt`).
- Orientation transform tables (front/top→rotation mappings) live in `openblocks\OpenModsLib-1.12.X\etc\orientations\*.txt`.
- 1.12.2 `EntityHangGlider` physics constants: "VSPEED_NORMAL -0.052 / VSPEED_FAST -0.176 sneak / VSPEED_MIN -0.32 / VSPEED_MAX 0.4, horizontal 0.03/0.1" (`PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (Phase A …)`).
- Tank capacity 16 buckets; xpJuice props "luminosity 10, density 800, viscosity 1500" (`ARCHITECTURE.md` → `### Tank`).
- Auto Enchant = 30 levels capacity; Auto Anvil = 45 levels (`ARCHITECTURE.md` → Auto Enchant/Auto Anvil).
- Elevator config keys: "travel 20, pass-through 4, XP ratio 0" (`ARCHITECTURE.md` → `### Elevator`).
- Sponge config: "`spongeMaxDamage` 256, `spongeRange` 3, `spongeStickRange` 3" (`ARCHITECTURE.md` → `### Sponge`).

---

## M. Repeated Mistakes

- Using 1.12.2/1.9+ parent files on 1.8.9: `item/generated` (glider/AA hoe) and `item/handheld` (AA) — `PORTING_LOG.md` → `## 2026-09-12 — Feature: Hang Glider (ROOT CAUSE FOUND…)`; also `block/block` parent (anvil) — `ARCHITECTURE.md` → `### Auto Anvil`.
- Re-adding item blockstates after proving they are useless for item variants: "Deleted again" — `ARCHITECTURE.md` → `### Hang Glider` fix loops 2–3; `PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (fix loop 3 — bake forensics…)`.
- Retrying variant-name form swapping after it was disproven: "Do NOT retry form-swapping without new evidence." — `ARCHITECTURE.md` → `### Hang Glider`.
- Assuming a fix will transfer (same numbers ≠ same pixels) for display transforms: `PORTING_LOG.md` → `## 2026-09-12 — Feature: Hang Glider (generated-TPP rejected…)`.
- Treating doc/proposed as verified is explicitly warned against: "Do NOT trust memory of this session's theories — several were disproven" — `PORTING_LOG.md` → `## 2026-09-11 — SESSION HANDOFF`.
- Using GDI+/System.Drawing for PNG edit (palette corruption): Fan fix loop 4 / handoff traps — `PORTING_LOG.md`.
- Making a fix that regresses another case (hopper tab preview after fix loop 1): `PORTING_LOG.md` → `## 2026-09-12 — Feature: Vacuum Hopper (fix loop 2 …)`.
- Self-caused compile errors: duplicated method brace in ClientProxy (sponge), package typo (glider) — `PORTING_LOG.md` → `## 2026-09-19 — Feature: Sponge + Sponge On A Stick (Phase C …)`, `## 2026-09-11 — Feature: Hang Glider (Phases C–E …)`.

---

## N. Repeated Solutions

- Reuse the "shower pattern" (item model = block parent + verbatim vanilla block-item display) — `ARCHITECTURE.md` → Auto Anvil, Hopper, Fan, Elevator, Sponge.
- Reuse the "glider pattern" (plain variant names + mesh definition returning MRL) — `ARCHITECTURE.md` → Slimalyzer.
- Reuse the "redstone-family flat-item display" for flat items — `ARCHITECTURE.md` → Glider, Slimalyzer, Sponge; `PORTING_LOG.md` XP fix loop 1.
- Explicit `TextureStitchEvent.Pre` for lazily-baked models — "STANDING LESSON" `ARCHITECTURE.md` → `### Vacuum Hopper`, `### Fan`.
- Smart model wrappers installed at `ModelBakeEvent` over a static base — `GliderItemModel`, `TankFrameModel`, `VacuumHopperModel`, `FanBlockModel` (superseded) (`ARCHITECTURE.md` multiple).
- Trust only log/bytecode/`javap`/probe evidence; mark theories INFERRED until VERIFIED — `PORTING_LOG.md` handoffs; `ARCHITECTURE.md` multiple.
- Per-feature local equivalents instead of a lib port — `ARCHITECTURE.md` every feature section.
- Java ImageIO for texture edits (never GDI+) — `PORTING_LOG.md` Fan fix loop 4 + handoff traps.
- Collision/bounds pattern: `setBlockBoundsBasedOnState` + offset collision — `ARCHITECTURE.md` → Auto Enchant table.

---

## O. Unverified Assumptions

The docs self-label many items INFERRED. Assumptions not shown to have been verified:

- Glider body rotation via `RenderLivingEvent.Pre` was "INFERRED" equivalent to the 1.12.2 ASM hook (`ARCHITECTURE.md` → `### Hang Glider`; `KNOWN_ISSUES.md` #4 originally "(was INFERRED)").
- Shower rotation follows "the vanilla stairs pattern (INFERRED, user eyes verify the arm touches the tank)" (`ARCHITECTURE.md` → `### XP Drain + XP Shower`).
- Fan rotation handedness: "Forge/GL share rotation handedness — user screenshots verify" and "same handedness assumption" (`ARCHITECTURE.md` → `### Fan`).
- Anvil rarity→weight threshold mapping: "INFERRED for modded weights, same numbers Mojang used" (`ARCHITECTURE.md` → `### Auto Anvil`).
- `EnumHand` removal consequences ("the 'glider in other hand, ignore' case cannot occur") (`ARCHITECTURE.md` → `### Hang Glider`).
- Texture colour-bleed mechanism for version difference: "INFERRED mechanism for the version difference" (`PORTING_LOG.md` → Hopper fix loop 4).
- Elevator placement rule and other names marked "INFERRED (compiler verifies)" throughout `ARCHITECTURE.md`.
- Fan stripe orientation "v+ edge assumed front — screenshots decide, flip if mirrored" (`PORTING_LOG.md` → Fan fix loop 4).
- Survival-vs-creative stack difference: "exact mechanism unproven" (`PORTING_LOG.md` → survival hand-hiding).

---



################ FILE: refined-storage.md ################
## F. Known Bugs / Known Issues (exact quote + path + heading)

### TREE B — `PORTING_STATUS.md`, heading `## Known bugs / deferred (all tracked, none silent)`
1. > "Render composition degraded to pass-through shells (disks/pattern/portable/TRSR, item color handlers, mesh definitions, model bake wrapping) — Slice 5."
2. > "Reader/writer IFluidHandler exposure DONE 2026-10-08 (TileReader/TileWriter implement IFluidHandler → channel tankReader/tankWriter) — pending in-game fluid IO test."
3. > "Upgrade-slot stack limits need 1.8.9 Slot-behavior verification — Slice 4b."
4. > "`keyHandled` field re-declared (1.11 GuiContainer origin) — verify grid search behavior, Slice 4b."
5. > "Durability-bar color is vanilla default (no getRGBDurabilityForDisplay) — Slice 5."
6. > "Pattern/security-card/wireless connected-state model variants — Slice 5."
7. > "Reader/writer energy channels removed with ForgeEnergy bridge — by design (L7.4)."
8. > "StorageDrawers drawer specialization dropped (generic IItemHandler path covers drawers) — by design."

### TREE B — other open bug statements
- `PORTING_STATUS.md`, heading `# PORTING_STATUS.md (updated 2026-10-09, Slice 5 HANDOFF — uncommitted tree, drive disks unverified)` and `## In progress`:
  > "DRIVE DISKS STILL UNCONFIRMED (user: still invisible in daylight)."
  > "TREE IS DIRTY (15 java + 2 json, uncommitted since c8f39a9) — do NOT commit with TEMP RS-DIAG logging present (BakedModelDiskDrive)."
- `PORTING_LOG.md`, heading `### Failure modes hit (for the record)` (Slice 5):
  > "1.8.9 IModel.bake returns IFlexibleBakedModel (not IBakedModel) — initial edit broke the override"
  > "Missing ModelBakery.registerItemVariants for mesh MRLs = missingno"
- `refinedstorage-1.8.9\errlist.txt` (heading: none; raw list): compile errors such as `ItemCore.java:19: error`, `ItemFluidStoragePart.java:21: error: cannot find symbol :: symbol: class List`, `ItemFluidStorageDisk.java:58: ... FluidContainerRegistry`. (Historical; a later build succeeded — see §J.)

### TREE A — known issues / non-bugs
- `PORTING_STATUS.md` heading `# PORTING_STATUS — Refined Storage 0.7.19 → 1.8.9`:
  > "Blocked: none. Known non-bugs: processor-gated recipes need solderer progression (by design); crafting_upgrade ModelBakery quirk (source-faithful); JEI search sync needs JEI installed (falls back cleanly)."
- No dedicated "Known bugs" section exists in TREE A (NOT STATED beyond the "known non-bugs" line).

---

## G. Previously Solved Problems (exact quote + path + heading)

### TREE A — `PORTING_LOG.md`
- Heading `## M01 fix — flat-item held transforms (DONE, user-reported, awaiting retest)`:
  > "Symptom (screenshots): silicon + quartz enriched iron held flat/oversized in third person."
  > "Fix: same `display` block added to `models/item/silicon.json`, `models/item/quartz_enriched_iron.json`; rule recorded in RENDERING.md for all future flat items."
- Heading `## M04 fix — missing CABLE registration (MY bug, user-reported crash, FIXED)`:
  > "Symptom: startup NPE `ModelLoader.setCustomModelResourceLocation (ModelLoader.java:1078)` ← `ClientProxy.preInit:60`"
  > "Fix: one line — `registerBlock(RefinedStorageBlocks.CABLE)`."
- Heading `## M05 fix — missing gui textures (MY bug, user-reported missingno, FIXED)`:
  > "Cause: multi-source `Copy-Item` to non-existent `textures/gui/` silently misplaced files"
  > "Fix: removed stray file, created dir, copied grid/crafting_grid/pattern_grid/crafting_settings PNGs individually + verified each."

### TREE B — `PORTING_STATUS.md` / `PORTING_LOG.md`
- `PORTING_STATUS.md` `## In progress`, heading `RF SKEW FIX 2026-10-09`:
  > "repeated FATAL NoSuchMethodError EnergyStorageAdv.setCapacity(I)V from TileController.readUpdate ... AA ships NEWER cofh RF API (1.8.9R1.2.0B1, wins classpath alphabetically) which REMOVED setCapacity(int)... Fix: EnergyStorageAdv decoupled from cofh entirely".
- `PORTING_STATUS.md` `## In progress`, heading `DISK-NBT SYNC FIX 2026-10-09`:
  > "1.8.9 chunk packets carry only writeToNBT ... has no update-tag mechanism ... Fix: TileDiskDrive/TileDiskManipulator now persist freshly-computed disk-state in write() and read it back in read()".
- `PORTING_STATUS.md` `## In progress`, heading `DRIVE RENDER FIX 2026-10-09`:
  > "1.8.9's S35 handler applies tile data but NEVER re-renders ... Fix: TileBase.onDataPacket now requests markBlockRangeForRenderUpdate".
- `PORTING_STATUS.md` `## In progress`, heading `ROOT CAUSE + FIX 2026-10-09`:
  > "ctor trans proved the bug — south (0,1,1) not (1,0,1) ... The Y rotation was passed as X ... Fixed both quatFromYXZ call sites in BakedModelTRSR".
- `PORTING_STATUS.md` `## In progress`, heading `RF SINK FIX 2026-10-09`:
  > "hierarchy inversion between embedded RF 1.7.10R1.0.2 ... and AA's 1.8.9R1.2.0B1 which wins the classpath ... Fix: TileController + TilePortableGrid now declare IEnergyHandler, IEnergyReceiver AND IEnergyProvider".
- `PORTING_STATUS.md` `## In progress`, heading `E/W SWAP REVERTED 2026-10-09`:
  > "user: swap build 'not fixed at all' ... the sign-flip hypothesis is rejected and reverted."
- `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)`, heading `DISK MANIPULATOR FREEZE FIX 2026-10-08`:
  > "root cause = SlotFilterType passed null to SlotItemHandler super + overrode only getItemHandler(), which is VIRTUAL on 1.11 but a dead override on 1.8.9 ... NPE on first slot touch ... Fix: pass live inventory to super + override getStack/putStack/isItemValid/decrStackSize/getItemStackLimit".
- `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)`, heading `EXTERNAL STORAGE NPE FIX 2026-10-08`:
  > "server-tick crash, NPE StorageItemItemHandler.getStacks:52 ... Fix: skip null/empty slots".
- `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)`, heading `GRID SHIFT-PULL FIX 2026-10-08`:
  > "1.8.9 Forge only REGISTERS that capability, never attaches it to players ... Fixed in ItemGridHandler + ItemGridHandlerPortable by wrapping explicitly: new PlayerMainInvWrapper(player.inventory)".
- `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)`, heading `DISK IN-HAND FIX 2026-10-08`:
  > "all 54 item models are builtin/generated with NO display section, so 1.8.9 applies identity hand transforms ... Added the exact vanilla display block to all 54 item models".
- `PORTING_LOG.md`, heading `## Slice 5 continued - smart-path root cause + session handoff (2026-10-09)`, heading `CUSTOM LOADER NEVER FIRED (proven end-to-end)`:
  > "1.8.9 ForgeBlockStateV1.getBlockLocation prepends 'block/' ... Old accepts() never matched -> silent vanilla fallback ... Fix: blockstates point at 'disk_drive_smart' / 'disk_manipulator_smart'".
  > "StackOverflowError at dev-client bake right after the first accepts() fix ... Fixed by the _smart split".

---

## K. Reusable Technical Knowledge

Every entry cites source path + heading.

### General MC 1.8.9
1. **Flat item hand transforms need an explicit `display` block.** 1.8.9 `builtin/generated` does NOT carry the implicit hand transforms that 1.9's `item/generated` carries. Vanilla 1.8.9 `assets/minecraft/models/item/iron_ingot.json` uses parent `builtin/generated` + explicit display: thirdperson rotation `[-90,0,0]` translation `[0,1,-3]` scale `0.55`; firstperson rotation `[0,-135,25]` translation `[0,4,2]` scale `1.7`.
   - `refined storage\refined storage 1.8.9\RENDERING.md`, heading `## Flat items (M01 fix, user-reported)`.
   - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## M01 fix — flat-item held transforms` (cites vanilla `iron_ingot.json`).
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `DISK IN-HAND FIX 2026-10-08` (same transform block; cites `paper/diamond`).
2. **1.8.9 `BlockModel` forbids `parent` + `elements` together** → `JsonParseException: BlockModel requires either elements or parent, found both`.
   - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### What was done` (Slice 2).
3. **Forge 1.8.9 bakes forge-blockstate variants under alphabetically-sorted keys; `ModelResourceLocation` matching is string-exact**, so mesh/wrap strings must be alphabetical.
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `MESH LESSON 2026-10-09`; also `PORTING_LOG.md` `### Failure modes hit (for the record)` (Slice 5).
4. **`IModel.bake` on 1.8.9 returns `IFlexibleBakedModel`, not `IBakedModel`.**
   - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### Failure modes hit (for the record)` (Slice 5).
5. **`ModelBakery.registerItemVariants` is REQUIRED for every mesh-returnable MRL, else missingno.**
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `MESH LESSON 2026-10-09`.
6. **A custom `StateMap` suppresses the blockstate `inventory` variant, leaving items missingno.**
   - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### What was done` (Slice 2).
7. **Chunk packets on 1.8.9 carry only `writeToNBT`; there is no update-tag mechanism.** Clients stay stale until a block update.
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `DISK-NBT SYNC FIX 2026-10-09`.
8. **The S35 handler (`NetHandlerPlayClient.handleUpdateTileEntity`) applies tile data but never marks for re-render.**
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `DRIVE RENDER FIX 2026-10-09`.
9. **1.8.9 has no `net.minecraftforge.energy` package** (no `CapabilityEnergy`/`EnergyStorage`/`IEnergyStorage`).
   - `refined storage porting project\PORTING\ASSUMPTIONS.md`, heading `## Non-blocking notes`; `API_DELTA.md` heading `## C1. Class-level mappings`; `FEATURE_LEDGER.md` heading `L7.4`.
10. **1.8.9 has classic `IFluidHandler`/`IFluidTank` but no `forge.fluids.capability.*`.**
    - `refined storage porting project\PORTING\ASSUMPTIONS.md`, heading `## Non-blocking notes`; `API_DELTA.md` `## C1`.
11. **Vanilla data structures absent on 1.8.9 (must be substituted):** `NonNullList`, `ItemStack.EMPTY`, `EnumHand`/off-hand, `ActionResult`/`EnumActionResult`, `ITextComponent`/`TextFormatting`, `SoundEvents`, `ItemColors`, `ItemOverrideList`, `KeyConflictContext.GUI`, `PlayerContainerEvent`, `BlockStateContainer`, `SPacketUpdateTileEntity`.
    - `refined storage porting project\PORTING\API_DELTA.md`, heading `## C1. Class-level mappings` and `## C4`.
12. **BLOCK quads = POSITION/COLOR/TEXTURE/LIGHTMAP (no NORMAL); ITEM quads = POSITION/COLOR/TEXTURE/NORMAL/PADDING_1B (no LIGHTMAP).**
    - `refined storage\refined storage 1.8.9\RENDERING.md`, heading `# RENDERING — 1.8.9 strategy`; `refined storage porting project\PORTING\RENDERING.md`, heading `## Decisions`.
13. **1.8.9 `BuiltInModelLoader`/`GameData` block→item map is populated only by block registration** (missing `registerBlock` → NPE at `ModelLoader.setCustomModelResourceLocation`).
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## M04 fix — missing CABLE registration`.

### General Forge
14. **`GameRegistry.register` + `setRegistryName` differ 1.8.9 vs 1.9+.** 1.8.9 uses `registerBlock(block, null)` + `registerItem(name, RS.ID)`; mod-id prefixing keeps names stable.
    - `refined storage porting project\PORTING\ARCHITECTURE.md`, heading `# ARCHITECTURE.md — adaptations (Slice 1)` (point 1); `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## Incompatibility register` item 2 / `## M01`.
15. **`TickEvent` is FML-bus-only, not Forge-bus.** Dual-bus listener needed.
    - `refined storage porting project\PORTING\ARCHITECTURE.md` (point 6).
16. **`CapabilityItemHandler` on 1.8.9 only registers the capability; players never receive it** → `player.getCapability(ITEM_HANDLER_CAPABILITY)` is always null. Use `new PlayerMainInvWrapper(player.inventory)`.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `GRID SHIFT-PULL FIX 2026-10-08`.
17. **`ItemHandlerHelper.insertItem` null-guards into a silent no-op** on 1.8.9.
    - Same heading as #16.
18. **`SlotItemHandler` reads its item-handler field directly on 1.8.9**; overriding `getItemHandler()` has no effect (unlike 1.11), so all six slot ops must be overridden.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `DISK MANIPULATOR FREEZE FIX 2026-10-08`.
19. **`BlockPistonBase.getFacingFromEntity`, `InventoryHelper.spawnItemStack`, `SPacketUpdateTileEntity` names** are 1.9-only and need per-feature remapping (`Block.spawnAsEntity`, S35, etc.).
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## Incompatibility register` item 7; `## M01` (`spawnItemStack → Block.spawnAsEntity`).
20. **ForgeGradle 2.1 `reobfJar` inside `gradlew build` can silently no-op; and `runServer`/`runClient` rewrite `build/libs` UNMAPPED.** Only an explicit `gradlew reobfJar` after every run reliably remaps; verify by MCP-name ABSENCE + mapped-call PRESENCE, scanned twice.
    - `refined storage porting project\PORTING\STATE.md`, heading `## Session handoff` (`IRON PRE-DEPLOY GATE`); `PORTING_LOG.md` headings `### Failure modes hit (for the record)` / REOBF INCIDENT #1–#4.
21. **FG 2.1 does not reliably re-sync `src` → `build/sources`**; delete `build/sources` + `build/classes` before `compileJava` (`build/tmp` preserved).
    - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### Failure modes hit (for the record)` (Slice 1).
22. **javap "func_ present" is insufficient** to prove a mapped jar — overrides show `func_` even when unmapped; the correct gate is MCP-name absence (`setCreativeTab`/`setHardness`/…).
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `## Completed (slices 3+4a+4b combined)` (REOBF INCIDENT #2).
23. **`ITickable.update()` vs `updateEntity`**: source already uses `ITickable` (compatible); `writeToNBT` is void on 1.8.9.
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## Incompatibility register` item 4 / `## M01`.

### Version-specific (RF / dependency interop)
24. **ActuallyAdditions 1.8.9 ships newer cofh RF (1.8.9R1.2.0B1) that wins the classpath alphabetically and REMOVED `setCapacity(int)`** → `NoSuchMethodError` if you embed older RF (1.7.10R1.0.2). Decouple the local energy storage from cofh.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `RF SKEW FIX 2026-10-09`.
25. **RF class hierarchy inverted between versions**: in embedded 1.7.10R1.0.2, `IEnergyHandler extends IEnergyProvider + IEnergyReceiver`; in AA's 1.8.9R1.2.0B1, `IEnergyHandler extends Connection` only, and Receiver/Provider extend Handler. Declaring only `IEnergyHandler` makes `instanceof IEnergyReceiver` false. Declare all three.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `RF SINK FIX 2026-10-09`.
26. **RedstoneFlux API 1.8 (`cofh.api.energy`, 12 files) is embedded as the energy bridge**; whitespace-only diff vs `RedstoneFlux-API-1.8-master` (Tree A) / embedded api package (Tree B). License LGPLv3, attribution kept.
    - `refined storage\refined storage 1.8.9\DEPENDENCIES.md`; `refined storage porting project\PORTING\DEPENDENCIES.md`, heading `# DEPENDENCIES.md (Slice 1)`.
27. **JEI 2.28 (1.8.9) API shape vs 3.x/4.x** (TREE A, M07): `IRecipeHandler.getRecipeCategoryUid(recipe)` overload is 3.x-only; `addRecipeCategoryCraftingItem` has no 2.28 equivalent; 3 empty deprecated lifecycle overrides required.
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## M07 — JEI support`.
28. **JEI 2.x deltas** (TREE B): categories+handlers on `IModRegistry` (no `IRecipeCategoryRegistration`); `RecipeHandlerSolderer` maps via `IRecipeHandler`; transfer handlers carry own uid; `getAllIngredients().get(0)`; modid `JEI` (1.8.9 uppercase); `after:JEI` load order.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `JEI SUPPORT (NEW SCOPE) 2026-10-09`.

### Mod-specific (Refined Storage)
29. **TREE A 0.7.19 port inventory**: "20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers" (`PORTING_STATUS.md`).
30. **TREE B 1.11.2 source inventory**: "497 .java / 840 files"; "33 block classes + 30 item classes"; "27 containers + 25 GUIs + 30 packets"; "blocks ×29, models/block ×22, models/item ×54, textures ×223, lang ×8".
    - `STATE.md` `## Mission`; `FEATURE_LEDGER.md` headings `L1`, `L2`, `L5`, `L8`; `PORT_PLAN.md` `## Slice 2`.
31. **Original-source quirks preserved** (TREE A): "processor-gated recipes need solderer progression (by design); crafting_upgrade ModelBakery quirk (source-faithful)".
    - `PORTING_STATUS.md`.
32. **Reader/writer fluid exposure substitutes capability fan-out with facing-gated classic `IFluidHandler`** delegating to `tankReader`/`tankWriter`.
    - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### What was done` (slices 3+4a+4b).
33. **The 0.7.19 port has no fluids** ("port has no fluids"), so the 1.2.x monitor rework was item-only.
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## M10`.

---

## M. Repeated Mistakes

1. **Unmapped/obfuscation deploy incidents — at least 4 documented times, all TREE B.** First-deployed jars were not reobfuscated, causing `NoSuchMethodError ItemBase.setCreativeTab`:
   - `PORTING_STATUS.md` `## Completed` (Slice 2 "REOBF INCIDENT") and `PORTING_LOG.md` `### Failure modes hit (for the record)` (Slice 2).
   - REOBF INCIDENT #2: `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)` ("ItemBase.setCreativeTab → client preInit NoSuchMethodError, crash-2026-10-08_15.23.36").
   - REOBF INCIDENT #3: same heading ("TWO user crashes 15:48:59 + 15:50:47 … FG 2.1 `reobfJar` inside `gradlew build` silently no-ops").
   - REOBF INCIDENT #4: `PORTING_STATUS.md` `## In progress` ("`runClient` (like `runServer`) rewrites build/libs UNMAPPED").
2. **False-clean verification repeated.** `PORTING_STATUS.md` `## In progress` / `PORTING_LOG.md`: "a single byte-scan returned 0 on a file that provably contained hits seconds later (transient read), and javap-failure/empty output also scores 0 hits".
3. **Stale build tree / no `clean`.** `PORTING_LOG.md` `### Failure modes hit`: "Always delete `build/sources`+`build/classes` before `compileJava`" and "FG 2.1 does not reliably re-sync src→build/sources".
4. **Multi-file `Copy-Item` to a non-existent directory silently misplaces files.** TREE A `PORTING_LOG.md` `## M05 fix — missing gui textures`: "multi-source `Copy-Item` to non-existent `textures/gui/` silently misplaced files (first PNG landed AS a file named `gui`)". TREE B `PORTING_LOG.md` also lists PowerShell quoting issues ("`$dst=\"...\"` quoting broke Copy-Item").
5. **PowerShell string/substring pitfalls (TREE B).** `PORTING_LOG.md` `### Failure modes hit (for the record)` (Slice 1): "`-eq` is case-insensitive: use `-cne`"; "`String.Replace` substring collisions (Items.QUARTZ inside RSItems.QUARTZ_ENRICHED_IRON)"; "Broad `world.`→`worldObj.` sweep broke `net.minecraft.world.World` imports (28 files)"; "`Select-String -LiteralPath` rejects wildcards".
6. **Hypothesize-then-revert (E/W orientation).** `PORTING_STATUS.md` `## In progress` `E/W SWAP REVERTED 2026-10-09`: the EAST↔WEST swap "changed nothing visible, so the sign-flip hypothesis is rejected and reverted."
7. **Repeatedly shipping TEMP diagnostic logging then removing it.** `PORTING_STATUS.md` `## In progress` and `STATE.md` mention "TEMP RS-DIAG logging removed again before shipping" multiple times (deploys 91A7EC4E with logging, CAD68423 diag, then "TEMP RS-DIAG logging removed").

---

## N. Repeated Solutions

1. **Reobf iron gate** (TREE B) applied repeatedly: "clean + build, EXPLICIT reobfJar, boot test, EXPLICIT reobfJar AGAIN … byte-scan twice … deploy with NO gradle task in between, scan Prism twice."
   - `STATE.md` `## Session handoff`; `PORTING_LOG.md` `### Failure modes hit`.
2. **Delete `build/libs` / `build/sources`+`build/classes` before rebuild** — repeated in `PORTING_LOG.md` `### Failure modes hit` (Slice 1 and Slice 2) and `PORTING_STATUS.md`.
3. **Verify binary copies by listing destination + jar contents** — TREE A `PORTING_LOG.md` `## M05 fix`; TREE B `### Failure modes hit` (Slice 2).
4. **Vanilla-parity `display` block copied verbatim to every flat item model** — applied repeatedly ("all 54 item models", "all future flat items get the same block verbatim"): TREE A `RENDERING.md` `## Flat items`; TREE B `PORTING_STATUS.md` `DISK IN-HAND FIX`.
5. **Decouple from cofh classes / rely only on stable interfaces** — used for both the RF skew fix and the RF sink fix: `PORTING_STATUS.md` `RF SKEW FIX` and `RF SINK FIX`.
6. **`markBlockRangeForRenderUpdate` from `onDataPacket`** as the generic client re-render trigger: `PORTING_STATUS.md` `DRIVE RENDER FIX` ("covers drive disks AND controller energy level").
7. **Null-guard 1.8.9 "null for empty" ItemStack slots** — applied to external storage, filter slots, comparer: `PORTING_STATUS.md` `EXTERNAL STORAGE NPE FIX`, `DISK MANIPULATOR FREEZE FIX`.
8. **Preserve source quirks/quirk documentation** — both trees repeatedly record "preserved quirks" rather than "fixing" them: TREE A `PORTING_LOG.md` `## M03`/`## M06`; TREE B `API_DELTA.md` `## C4`.

---

## O. Unverified Assumptions / Unproven Claims

1. **TREE A full-completeness claim is unproven for gameplay.** `PORTING_STATUS.md` `# PORTING_STATUS…` says "Port complete"; but M03/M04/M06/M07/M09/M10 say "gameplay test pending". Only M01, M02, M05, M08 are marked user-verified.
2. **TREE B `FEATURES.md` marks autocrafting, solderer, energy, fluids, events/security/redstone/wrench as only "CODE" (compiles), not PLAY.** `FEATURES.md` `# FEATURES.md — parity/status (Slice 1)`.
3. **TREE B drive-disk render is unconfirmed.** `PORTING_STATUS.md` `# PORTING_STATUS…`: "DRIVE DISKS STILL UNCONFIRMED (user: still invisible in daylight)."
4. **Stale-jar uncertainty is explicitly an unverified assumption.** `PORTING_STATUS.md` `## In progress`: "user never confirmed testing the deployed jar — no RS-DIAG lines ever received, so treat 'still broken' reports as possibly stale-jar".
5. **`SOURCE_VERSION` 1.4.21 is asserted but not corroborated by the changelog.** `STATE.md` `## Mission` and `ASSUMPTIONS.md` `## Mission parameters` say "1.4.21", but `refinedstorage 1.11.2\CHANGELOG.md` top entry is `### 1.4.20` with no 1.4.21 entry.
6. **1.8.9 capability API availability was initially "UNVERIFIED".** `STATE.md` `## Top 5 risks` item 1: "Whether Forge 11.15.1.2318 has the capability API is UNVERIFIED". (Later `API_DELTA.md` claims it exists — but the initial risk was never explicitly closed with a quoted test.)
7. **Permission basis was open.** `ASSUMPTIONS.md` `## Open blocking questions` item 6; `STATE.md` `## Gate status (Phase 0)` 0a "PASSED (provisional) … Awaiting user confirm on permission basis (author vs permission)."
8. **No runtime baseline of the original 1.11.2 mod was run.** `STATE.md` `## Gate status (Phase 0)` 0d: "Runtime baseline of original 1.11.2 mod NOT run yet — proposed waive to source-derived parity".
9. **Display availability unverified.** `ASSUMPTIONS.md` `## Mission parameters`: "display: 1 screen (client launch presumed possible, unverified)"; `STATE.md` 0c "TO CHECK".
10. **TREE A `## Incompatibility register` items 2,3,5,7** are marked "pending"/"verify per-feature" with no recorded resolution.
11. **TREE B Slice-5 static verification claims are not gameplay proof.** `PORTING_STATUS.md`: "verified statically (bake clean, TRSR math executed offline = sane placements, sync + smart paths confirmed in Forge sources)" — explicitly offline/static, not in-game.
12. **JEI/Tesla/MCMP/OC availability assumptions.** `ASSUMPTIONS.md` `## Open blocking questions` item 7 ("keep as soft-deps where 1.8.9 builds exist, else stub? (default: soft-depend…)") was defaulted, not confirmed.

---



################ FILE: thermal-expansion.md ################
## F. Known Bugs

### Copy A

- `PORTING_STATUS.md` §Known bugs: **"- (none)"**.
- `TEST_MATRIX.md` lists open/partial items (not framed as "bugs"):
  - `S1.8` / `S2.5` / `S3.7`: "PARTIAL (… full restart round-trip pending)".
  - `S1.7` secondary-output chance "NOT ASSERTED".
  - `S3.16` BuildCraft interop "NOT ASSERTED this slice".
- Documented known limitations (by design), `CLIENT_TEST.md` §Notes / known limitations:
  - "The 1.5.2 dispenser bucket behaviours are not ported; the glowstone 'condense into Glowstone'
    update-tick branch is not ported." (`CLIENT_TEST.md` slice 6 notes; also `PORTING_LOG.md` `S6-D7`).
  - "The Liquiduct (liquid conduit) and the item conduit base are later slices."
- `PORTING_STATUS.md` §Blocked also records the Smelter/Hardened Glass stand-in.

### Copy B — `PORTING_STATUS.md` §5 Known bugs (port)

- **White-dot shimmer at fluid-window seams:** "PARKED as documented-open (user order 2026-09-22,
  may return later) … Prime suspect open: environmental/driver-level". — `PORTING_STATUS.md` §5;
  also `SESSION_HANDOFF.md` §5.
- "Transposer running face: CLOSED 2026-09-22" — `PORTING_STATUS.md` §5 (resolved, listed under known bugs).
- "Cell item brightness/trim: CLOSED 2026-10-24" — `PORTING_STATUS.md` §5.
- `PORTING_STATUS.md` §5: "All-tin frames RETIRED …"; "B-INV, B-HELD outcomes SUPERSEDED by the
  session-4 rebuild … 'Tabs absent by design' SUPERSEDED by session 5 …".
- `FIX_SUMMARY.md` documents a fixed bug (client energy GUI sync, `NoSuchMethodError:
  cofh.api.energy.EnergyStorage.setCapacity(I)V`; reflection fallback used `getField()` instead of
  `getDeclaredField()`) — `FIX_SUMMARY.md` §Issue/§Root Cause.
- Runtime crash reports present (5) in `ThermalExpansion-1.8.9\run\crash-reports\`; e.g.
  `crash-2026-09-22_18.17.02-server.txt` shows `NoClassDefFoundError:
  cofh/thermalexpansion/test/TestPrecipExtruder` from `ThermalExpansion.java:147` (a dev harness
  leftover, not a shipped bug). Not referenced in any prose doc.

---

## G. Previously Solved Problems

### Copy A (`PORTING_LOG.md` / client fix passes)

- Every model missingno from 1.9+ `"scale": 0.55` scalar (must be a JsonArray) — `S1-F1` / `CF1-1`
  in `PORTING_LOG.md` §"Slice 1 client fix pass 1".
- TESR-only `-1` render type drew nothing — `CF1-2` (§Slice 1 client fix pass 1).
- Machine item flat sprite → 3D block model — `CF1-4`.
- Six coplanar nested cubes z-fighting → one cube, one quad per face — `CF2-1`
  (§Slice 1 client fix pass 2).
- Opaque orange-brown front face from a trim quad with a transparent `Config_None` sprite —
  `CF2-2`; same root cause as the archive's R5/R4 record (`PORTING_LOG.md` §Slice 1 client fix pass 2).
- Double texture registration orphaning a sprite (zero-area UVs → atlas (0,0) orange) — `CF2-9`;
  recurrence guarded in `RENDERING.md` §Known deviations ("Never register the same texture file twice").
- GUI title = info text; tooltip offset; missing tab icons — `CF2-6/7/8`.
- Engine render type `2` (legacy chest path) causing mirrored/flipped oversized held item — `S3-F4-1`
  (`PORTING_LOG.md` §Slice 3 client fix pass 4; `RENDERING.md` §Engines).
- GUI water tint darkening `water_still` — `S3-F5-1`.
- Conduit item invisible 3rd person; z-fight; sneak-dismantle needing `doesSneakBypassUse` —
  `S4-F1-1..6`.
- 1.9+ `item/generated` parent missing → `builtin/generated` — `S6-F1-1`.
- Forge fluid blockstates ignoring `custom` without `"forge_marker": 1` → every fluid loaded as
  water — `S6-F1-3`.
- `MachineModel` cache key masking 24 bits truncating the fluid index (ender→lava) — `S6-F3-1`.
- `null` sprite lookup under never-registered icon names leaving a see-through window — `S6-F4-1`.
- Glowstone/ender effects casting to `EntityLiving` instead of `EntityLivingBase` (client crash) —
  `S6-F2-4`.
- Bucket animated strips missing `.png.mcmeta` — `S6-F2-2`.

### Copy B (`PORTING_LOG.md` sessions / `FIX_SUMMARY.md`)

- B-FRAME: any model with both `parent` and `elements` throws `JsonParseException("...found both")`
  in Forge 1.8.9 `ModelBlock.Deserializer` — `PORTING_LOG.md` §"2026-09-08 — Session 3".
- B-INV: `getMetaFromState` returning constant 0 collapsed 8 states onto one global id (chunk
  corruption) — fixed with bijective 0–7 mapping — same section.
- TESR overlay F3+A flicker → replaced by baked two-pass `BakedMachineModel` — `RENDERING.md` §R5.
- GUI energy short-truncation (S31) → capacity+energy split across 4 bars, capacity first —
  `SESSION_HANDOFF.md` §6.
- ActuallyAdditions-class RF-API `EnergyStorage.setCapacity` `NoSuchMethodError` → own
  `EnergyStorageAdv` subclass — `PORTING_STATUS.md` §6; `FIX_SUMMARY.md`.
- Energy NBT load-clamp (up-tier data loss) — `PORTING_STATUS.md` §6.
- Accumulator rain: Forge `getTopSolidOrLiquidBlock`/`canSeeSky` return incorrect results; replaced
  with a direct column scan — `PORTING_STATUS.md` §6.
- FML `RecipeSorter.getPriority()` infinite-hang on unregistered recipe classes — `SESSION_HANDOFF.md`
  §6; `PORTING_LOG.md` §"2026-10-23 — Session 21".
- Cell item all-Creative metadata collapse (damageable item → `ItemModelMesher.getMetadata` returns 0)
  — `SESSION_HANDOFF.md` §6; `PORTING_LOG.md` §"2026-10-24 — Session 22".
- Cell item GUI orientation mismatch `R_x(210)*R_y(-45)` vs `R_x(210)*R_y(-135)` → `display.gui.rotation
  [0,90,0]` — `SESSION_HANDOFF.md` §6.
- Cell item tint via `getColorFromItemStack` (RenderItem overwrites vertex colours) — same section.

---

## K. Reusable Technical Knowledge

### General MC 1.8.9

- `BlockContainer.getRenderType()` is `-1` in 1.8.9; `BlockRendererDispatcher.renderBlock` only
  renders the baked model when `getRenderType() == 3` — `RENDERING.md` §Machine block; `PORTING_LOG.md`
  `CF1-2`.
- Render type `2` is the legacy **chest** path; `LayerHeldItem` composes a chest transform; use `3`
  + `canRenderInLayer()==false` (or `-1`, which drops digging particles) — `RENDERING.md` §Engines;
  `HANDOFF.md` §Harness notes; `PORTING_LOG.md` `S3-F4-1`.
- Multi-frame texture (height ≠ width) must ship `.png.mcmeta` (`{"animation":{}}`) or the stitcher
  rejects it (`broken aspect ratio and not an animation`) — `RENDERING.md` §Model/asset gotchas;
  `HANDOFF.md` §Harness notes; `PORTING_LOG.md` `S2-F1-3`.
- 1.8.9 stitches blocks and items into one atlas; `TextureStitchEvent.Pre` fires once —
  `RENDERING.md` §Known deviations.
- Item model scalar `"scale"` must be a JsonArray — `PORTING_LOG.md` `CF1-1`.
- Registry names must be lowercase; blockstate file name follows the state mapper, not the registry
  name — `SESSION_HANDOFF.md` §6 (Copy B); `RENDERING.md` §Model/asset gotchas (Copy A).
- `ModelLoader.setCustomModelResourceLocation` in `init` is too late; must be end of preInit —
  `SESSION_HANDOFF.md` §6 (Copy B).
- `ItemStack.stackTagCompound` is private → use accessors — `ARCHITECTURE.md` §13.1 (Copy B);
  `API_DELTA.md` (Copy A).
- 1.8.9 flat-item parent is `builtin/generated`, never `item/generated` (1.9+) — `STATE.md`
  §Reference notes; `PORTING_LOG.md` `S6-F1-1`.
- `EntityPlayer`/`EntityPlayerSP` extend `EntityLivingBase`, not `EntityLiving` — `PORTING_LOG.md`
  `S6-F2-4`; `CLIENT_TEST.md` §Fix pass 2.
- `Item.doesContainerItemLeaveCraftingGrid` does not exist in 1.8.9 (added 1.9) — `DEPENDENCIES.md`
  §2 (Copy B).
- `ItemStack.stackTagCompound`/numeric metadata behaviour: a damageable item collapses metadata via
  `ItemModelMesher.getMetadata`; durability bar can be kept via `showDurabilityBar` — `SESSION_HANDOFF.md`
  §6 (Copy B); `STATE.md` §Reference notes (Copy A).
- 1.8.9 `RenderItem` overwrites vertex colours for tinted quads (`LightUtil.renderQuadColor` /
  `WorldRenderer.putColor4`) → supply shade via `getColorFromItemStack` tint indices — `SESSION_HANDOFF.md`
  §6 (Copy B); `STATE.md` §Reference notes (Copy A).
- `/setblock` requires the `replace` keyword before the NBT (7th arg); 1.9 `[state=...]` not accepted —
  `HANDOFF.md` §Harness notes; `PORTING_LOG.md` §Harness notes.
- With no players connected only the spawn region loads; `setworldspawn` first — `HANDOFF.md`
  §Harness notes; `PORTING_LOG.md` §Harness notes.
- `testforblock` list matching semantics ("each pattern element matches some actual element"; empty
  pattern requires empty actual list) — `STATE.md` §Reference notes.

### General Forge

- `TextureMap.registerSprite` caches by location **string** but looks up by location **object**:
  registering the same file twice orphans the first sprite (zero-area UVs, samples atlas (0,0)) —
  `RENDERING.md` §Known deviations; `STATE.md` §Reference notes; `PORTING_LOG.md` `CF2-9`.
- Forge blockstate `custom` data needs `"forge_marker": 1`; the vanilla parser drops `custom` —
  `STATE.md` §Reference notes; `PORTING_LOG.md` `S6-F1-3`.
- A blockstate variant's `"model"` is a path under `models/block/`; a model's `"parent"` is a full
  path — `RENDERING.md` §Engines.
- A GUI element drawing an atlas sprite must bind the block atlas first (`RenderUtils.setBlockTextureSheet()`)
  — `RENDERING.md` §Engines.
- `getRenderType()` `-1` drops `EffectRenderer.addBlockHitEffects`/`EntityBlockDustFX.Factory` (digging
  particles) — `RENDERING.md` §Engines.
- `OreDictionary.getOres` returns `List`, not `ArrayList` — `API_DELTA.md` §General.
- Forge `Configuration` retained (same class in 1.8.9) — `API_DELTA.md` §General.
- Forge 1.8.9 `ModelBlock.Deserializer` rejects a model with both `parent` and `elements` — Copy B
  `PORTING_LOG.md` §"Session 3".
- FML `RecipeSorter.getPriority()` bug: unknown recipe classes can hang the server at load-complete —
  Copy B `SESSION_HANDOFF.md` §6; `PORTING_LOG.md` §"Session 21".

### Version-specific (1.5.2 → 1.8.9)

- Entire 1.5.2 `net.minecraftforge.liquids` package gone → Forge fluid API; `ITankContainer.fill(int,..)`
  overloads dropped, `canFill`/`canDrain` added — `API_DELTA.md` §Fluids; `S3-D1`/`S6-D5`.
- `@NetworkMod`/`Packet250CustomPayload` → `SimpleNetworkWrapper` — `API_DELTA.md` §General; `S1-D3`.
- `ForgeDirection` → `EnumFacing`; 4-bit metadata → `IBlockState`/`IProperty` — `API_DELTA.md` §General.
- 1.5.2 `ICrafting.sendProgressBarUpdate` shorts truncate to 16-bit → split values into capacity-first
  bars — Copy B `SESSION_HANDOFF.md` §6; `ARCHITECTURE.md` §13.3.
- A wooden BuildCraft engine cannot feed a TE machine (`maxEnergyExtracted`=1 vs TE
  `minEnergyReceived`=2) — `HANDOFF.md` §Harness notes; `PORTING_LOG.md` `S2-D8`.
- 1.5.2 TE `PowerProviderAdv.configure(0, 2, …)` semantics preserved verbatim — `API_DELTA.md` §Energy.
- 1.5.2 `cofh.block.BlockFluidClassic` was upstreamed into Forge — `PORTING_LOG.md` `S6-D1`.

### Mod-specific (Thermal Expansion / CoFH)

- Block item vs plain item icons: 1.5.2 drew block items via the ISBRH `renderInventoryBlock`
  (per-type sprite + core), plain items via `IItemRenderer.renderItem` — `STATE.md` §Reference notes;
  `CLIENT_TEST.md` `S5-F1-1`; `RENDERING.md` §Tesseracts.
- The energy cell/tesseract frame is a 12-quad **hollow shell** (outer + 6 inner plates), not a
  cut-out ring — `RENDERING.md` §Energy cell.
- Core UVs must be copied verbatim from `CCModel.generateBlock` (block-space UVs), not a per-face
  round robin — `RENDERING.md` §Energy cell / §Tesseracts.
- Fluid-machine running face recipe (Copy B, "BINDING recipe for Nullifier-class ports", user-verified
  2026-09-22): per-type measured transparent window, +1 texel overlap, flush CUTOUT frame, recessed
  SOLID fluid, 0.5 UV insets, transparent-RGB-flooded art — `RENDERING.md` §R5b.
- 1.7.10 blocks atlas auto-prepends `textures/blocks/` (items: `textures/items/`); 1.8.9 JSONs use
  literal `thermalexpansion:blocks/...` paths with the SAME files — `DEPENDENCIES.md` §2; Copy B
  `RENDERING.md` §R5.
- CoFH config overlay icons ARE the trim art; top default trim is BLUE (`defaultSides[1]=1`) —
  Copy B `SESSION_HANDOFF.md` §6; Copy A `RENDERING.md` §Machine block.

---

## M. Repeated Mistakes

### Copy A (recurring traps)

- **Missing `.png.mcmeta` on an animated strip** recurs: `S2-F1-3` (energy cell liquid),
  `S3-F1-1` (engine atlas), `S6-F2-2` (buckets) — `PORTING_LOG.md`.
- **9-vs-1.8.9 model syntax** (`renderItem` blending, `item/generated`, JsonArray scale) recurs —
  `CF1-1`, `S5-F3-1`, `S6-F1-1`.
- **Silent `null` sprite → see-through hole** recurs — `S6-F2-1` then again `S6-F4-1`
  (`PORTING_LOG.md` §Slice 6 client fix passes 2 and 4; explicitly called "the `S6-F2-1`-class trap again").
- **Packed-state cache key masking too few bits** — `S6-F3-1`.
- **Registers the same texture file twice** — `CF2-9` (and warned as `S2-F2-9`; `S6-D4` avoids it).

### Copy B (recurring traps)

- **"NO defect" rounds** — repeated user reports investigated and closed as non-defects
  (`Session 10` trim thread, `Session 3 round 2` "placeable frames", `Session 14` white dots)
  — `PORTING_LOG.md` headings.
- **Stale deploy** recurred: "the deployed jar was stale (my fault)" (`Session 14 round 4`) and
  "stale incremental build shipped old diag (my fault)" (`Session 10 round 13`) — `PORTING_LOG.md`.
- **Fixed the wrong files** — `Session 7 (round 2)`: "fixed the WRONG files — live models found via
  getModelName".
- **Charge/tint brightness rework** took multiple passes — `SESSION_HANDOFF.md` §6; `PORTING_LOG.md`
  §"Session 22".
- **Frame/trim misrender** cost multiple rounds before `BakedMachineModel` — `RENDERING.md` §R5.

---

## N. Repeated Solutions

- **Resolve sprites from the owning object** (Forge `Fluid.getStill()`) rather than by icon name —
  Copy A `S6-F4-1`, citing Copy B's `BakedMachineModel.resolveFluidSprite` — `PORTING_LOG.md` §Slice 6
  fix pass 4; `RENDERING.md` §Fluid blocks.
- **Share one sprite object between keys that resolve to the same file** — `RENDERING.md` §Known
  deviations; `CF2-9`.
- **Split non-square/non-atlas art into a square atlas copy + a `particle` crop** — `RENDERING.md`
  §Engines (`make_engine_atlas.ps1`).
- **Bake two render passes into one `ISmartBlockModel` over `ExtendedBlockState`** — Copy A
  `RENDERING.md` §Machine block; Copy B `RENDERING.md` §R5 (`BakedMachineModel`).
- **Opaque animated sprite copies** (`EnergyCell_Core`/`Tesseract_Core`, `make_opaque_core.ps1`) because
  `RenderItem` blends item models — `STATE.md` §Reference notes; `RENDERING.md` §Energy cell.
- **RecipeSorter.register for every custom `IRecipe` class** — Copy B `SESSION_HANDOFF.md` §6.
- **FakePlayer-capturing listener / manual clock advance / spaced test spots** in probes — Copy B
  `SESSION_HANDOFF.md` §6.

---

## O. Unverified Assumptions

### Copy A

- `ASSUMPTIONS.md` §LEGAL GATE: license situation "INFERRED"; "No original license text exists to
  copy; this is recorded as a known deviation."
- `ASSUMPTIONS.md` §Other assumptions: "the earlier 'classpath collision' worry was unfounded"
  (#2); "Source baseline | SOURCE-DERIVED (no 1.5.2 runtime available)" (`STATE.md` §Gate status).
- `ASSUMPTIONS.md` #6–8: "No client launch from here"; "`setupDecompWorkspace` is never run";
  "`runClient` is never run".
- `PORTING_LOG.md` `S5-D8`: `energyRequest` double-inversion "looks unintended but is the shipped
  behaviour and is preserved verbatim."
- Untested edges acknowledged: `TEST_MATRIX.md` `S1.7` secondary-chance roll "NOT ASSERTED";
  `S3.16` BC interop "NOT ASSERTED"; restart round-trips `S1.8`/`S2.5`/`S3.7` "PARTIAL".

### Copy B

- `DEPENDENCIES.md` §1.6/§1.7: external integrations "null-guarded/reflective; none needed"; CCL path
  "slated for removal" (not yet done).
- `ARCHITECTURE.md` §11/§12 explicitly "PROPOSED, not implemented".
- `FEATURES.md` items marked `[?] NEEDS INVESTIGATION` (Pump, Extender, Workbench-false, ChunkLoader/
  Lexicon, Miner "appears unregistered/dead").
- `PORTING_STATUS.md` §14: "None blocking."
- Copy B `RENDERING.md` §R4/R9/R13 unresolved approach decisions.

---

