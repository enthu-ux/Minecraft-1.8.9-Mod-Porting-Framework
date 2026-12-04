# 05 — REJECTED APPROACHES (Known Failures)

### Minecraft 1.8.9 Mod-Porting Framework — Cross-Mod Analysis (Stage 2)

- **Date:** 2026-12-04
- **Inputs:** the 12 extraction files (`staging/extractions/*.md`, record IDs cited below),
  `staging/extractions/00_INDEX.md`, `staging/_audit/_HARVEST_knowledge.md`,
  `staging/_audit/_HARVEST_crosscut.md`, `staging/00_DOCUMENTATION_INVENTORY.md`, and the
  original port docs cited inside each record.
- **Read-only:** No original document or source file was modified. This stage only collects and
  preserves failures; it writes no final universal documentation.
- **Scope collected:** (a) every record whose `## Verification` is `REJECTED`; (b) every entry
  documented under `## Incorrect Approaches` in every record, including successful records.
- **Not resolved:** contradictions are referenced but not settled. Cross-reference
  `07_DOCUMENTATION_CONFLICTS.md` for the contradiction catalogue.

Legend for **Definitive?**: **Definitive** = the failure is an engine/API/parser fact for the
pinned target stack (MC 1.8.9 / Forge 11.15.1.2318 / MCP stable_22 / FG 2.1 / Gradle 2.7 / JDK 8)
or was reproduced independently across ≥2 mods. **Conditional** = the failure is
environment-, toolchain-, incremental-state-, backend-version-, or design-specific and may not
recur elsewhere. **Definitive (design)** = a deliberate scope/user decision, not a technical
failure.

> Note on `00_INDEX.md` §5: it lists "`REJECTED` … e.g. `RENDER-020` baked cable, `MIXIN-013`
> coremod removal, `ENERGY-003` collision originally feared then disproven." Only `RENDER-020`
> carries a `REJECTED` verification in the record body; `MIXIN-013` is a design removal and the
> "collision feared then disproven" text is `ENERGY-009` (`S1-D1` vs `S2-D7`), **not**
> `ENERGY-003`. This label drift is carried forward to `07_DOCUMENTATION_CONFLICTS.md`.

---

## 0. Counts

| Measure | Count |
|---|---|
| Records whose `Verification` contains `REJECTED` | 2 (`MODEL-024` partially; `RENDER-020`) |
| Records with an explicit `## Incorrect Approaches` section | 216 (all; many say "None documented") |
| Records with ≥1 documented failed approach collected below | 168 |
| Explicitly rejected-in-game prototype | 1 (`RENDER-020`) |
| Disproven theories/assumptions captured | ≥6 (`MODEL-024`, `ENERGY-005`, `ENERGY-009`, `ITEM-017`, `MODEL-024`, `RENDER-007`) |
| Recurrences of the same failure class across ≥2 mods | ≥30 (toolchain/asset/reobf/side-safety/model-parent/sprite/RF-clash) |

Counts are derived from the extraction files only; they are not independently re-verified.

---

## 1. Build / Toolchain / Reobfuscation / Deployment (`BUILD-`)

**BUILD-001 — inherited r26 toolchain baseline** (ActuallyAdditions and all ports; r26 1.8.9 fork)
- Attempted: keep Forge `1.8.9-11.15.1.1764`, `jcenter()` + `http://files.minecraftforge.net/maven`, `runDir="idea"`.
- Failed because: Forge 1764 absent from the offline Gradle cache (would force forbidden `setupDecompWorkspace`); dead/http-only repos; `runDir` collides with the IDE dir.
- Replaced by: Forge 2318 + `stable_22` + https repos + `runDir="run"` (BUILD-001 Correct Solution).
- Definitive?: Conditional (machine cache/toolchain).
- Evidence: `actually additions/PORTING/PORTING_LOG.md` §`## M0 — toolchain + baseline`; `…/STATE.md` §`## Environment reminders`.
- Winner: BUILD-001.

**BUILD-002 — trusting `:reobfJar` "ran"** (IC2 Classic; Refined Storage Tree B; 1.7.10/1.11.2→1.8.9)
- Attempted: (i) trust `gradlew build` printed `:reobfJar`; (ii) re-run reobf inside `build`; (iii) javap `func_` presence; (iv) single byte-scan.
- Failed because: FG 2.1 `reobfJar` inside `build` can silently no-op; stale rangemap state; unmapped jar yielded production `NoSuchMethodError`.
- Replaced by: explicit `gradlew reobfJar` after `clean`+full build, plus two-direction javap + byte-scan.
- Definitive?: Conditional (FG 2.1/Gradle 2.7; not deterministic — extrautilities/Thermal describe successful in-build reobf — see BUILD Open Question 1).
- Evidence: `ic2 classic/KNOWN_ISSUES.md` §`## Build hygiene…`; `refined storage porting project/PORTING/PORTING_STATUS.md` §`REOBF INCIDENT #3`.
- Winner: BUILD-002; related BUILD-005/006/011.

**BUILD-003 — "small javap sample" gate and pre-smoke verify order** (IC2 Classic; 1.7.10→1.8.9)
- Attempted: verify with a small javap sample; order build → verify → smoke → deploy.
- Failed because: `runServer` repacks `build/libs` incrementally (MIXED jar, old classes revert to MCP); the verified pre-smoke jar ≠ shipped post-smoke jar.
- Replaced by: wide two-direction javap → record hash → deploy with no Gradle between verify and copy → smoke LAST.
- Definitive?: Conditional (same toolchain).
- Evidence: `ic2 classic/KNOWN_ISSUES.md` §`## Build hygiene` UPDATE 2026-09-15 (batch-8 `C181…`); `ic2 classic/HANDOFF.md` top blockquote.
- Winner: BUILD-003/BUILD-011.

**BUILD-004 — verify-before-run, deploy-after** (Refined Storage Tree B; 1.11.2→1.8.9)
- Attempted: verify reobf before `runServer`/`runClient` and deploy after.
- Failed because: FG 2.1 run tasks rewrite `build/libs` UNMAPPED.
- Replaced by: iron pre-deploy gate (clean+build, explicit reobf, boot, explicit reobf again, scan twice, deploy with no task between).
- Definitive?: Conditional (FG 2.1 run tasks).
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`EXTERNAL STORAGE NPE FIX`; `…/STATE.md` §`## Session handoff` (`IRON PRE-DEPLOY GATE`).
- Winner: BUILD-004.

**BUILD-005 — javap `func_` PRESENCE as the reobf gate** (Refined Storage Tree B; 1.11.2→1.8.9)
- Attempted: assert `func_` present on `BlockBase`.
- Failed because: overrides carry the SRG name even in unmapped jars → false pass → client preInit `NoSuchMethodError ItemBase.setCreativeTab`.
- Replaced by: MCP-name ABSENCE (0 hits on 5 probe classes) **plus** a present mapped call.
- Definitive?: Definitive (reobf mechanic; corroborated by extrautilities/BuildCraft).
- Evidence: `refined storage porting project/PORTING/PORTING_LOG.md` §`### Failure modes hit` (Slices 3+4a+4b).
- Winner: BUILD-005 refines BUILD-002.

**BUILD-006 — single byte-scan / javap-failure count of 0 as "clean"** (Refined Storage Tree B; 1.11.2→1.8.9)
- Attempted: one byte-scan; treat empty/failed `javap` output (PowerShell `Measure-Object` = 0) as clean.
- Failed because: transient/racy read returned 0 on a file with hits seconds later; empty output scores 0.
- Replaced by: scan twice (both 0) + require a present mapped call.
- Definitive?: Conditional (Windows/PowerShell transient + `Measure-Object`).
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`REOBF INCIDENT #3`.
- Winner: BUILD-006; root cause of the transient read is **not** documented (see `06_UNRESOLVED_QUESTIONS.md`).

**BUILD-007 — relying on incremental `compileJava` after source edits** (Refined Storage Tree B; 1.11.2→1.8.9)
- Failed because: FG 2.1 does not reliably re-sync `src`→`build/sources`; stale classes persisted.
- Replaced by: delete `build/sources`+`build/classes` before `compileJava` (keep `build/tmp`).
- Definitive?: Conditional (FG 2.1).
- Evidence: `refined storage porting project/PORTING/PORTING_LOG.md` §`### Failure modes hit` (Slice 1/Slice 2).
- Winner: BUILD-007.

**BUILD-008 — bare `gradlew clean` to force rebuild** (ActuallyAdditions et al.; all)
- Failed because: destroys reusable decompiled MC sources under `build/tmp/recompileMc`; offline build then needs a re-decompile.
- Replaced by: delete only `build/classes|libs|resources` (or `sources`+`classes`).
- Definitive?: Definitive (environment rule) — though IC2's "run `clean`" wording conflicts (see BUILD Open Question 3 / `07_DOCUMENTATION_CONFLICTS.md`).
- Evidence: `actually additions/PORTING/STATE.md` §`## Environment reminders`; `thermal expansion classic/…/HANDOFF.md` §`## Constraints / ritual`; `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §`## Next action`.
- Winner: BUILD-008.

**BUILD-009 — blaming model bindings / trusting incremental packaging** (DartCraft; 1.5.2→1.8.9)
- Failed because: `processResources` UP-TO-DATE + reobf repack shipped a jar missing assets → missingno that looked like a binding bug.
- Replaced by: `clean build` + `jar tf … | Select-String <asset>` before blaming bindings.
- Definitive?: Conditional (FG packaging).
- Evidence: `DartCraft-1.8.9/docs/HANDOFF.md` §`## 3. Rules for the next agent` item 7; `…/PORTING_STATUS.md`.
- Winner: BUILD-009.

**BUILD-010 — calling inherited MC methods on `this` inside a mod subclass** (BuildCraft; AE1; 1.5.2→1.8.9)
- Failed because: `invokevirtual` owner is the mod class → reobf leaves the MCP name → production `NoSuchMethodError ItemBuildCraft.setCreativeTab`; AE1 interface re-declaration → `AbstractMethodError` in production only.
- Replaced by: route through `super`/an MC-typed reference; verify with javap.
- Definitive?: Definitive (FG reobf limitation; dev-jar smokes cannot catch it).
- Evidence: `BuildCraft porting/…/API_DELTA.md` §`## Reobfuscation Constraint`; `_audit/ae1-189.md` §K.
- Winner: BUILD-010.

**BUILD-011 — copy-after-smoke / Gradle between verify and copy / no hash receipt** (all ports)
- Failed because: run tasks repack output; the deployed jar may differ from the verified one.
- Replaced by: the recurring deploy ritual (verify → record hash → copy with no Gradle → verify Prism copy → smoke last).
- Definitive?: Definitive (recurring discipline).
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`M1/M2 deployment`; `ic2 classic/HANDOFF.md` top blockquote; `DartCraft-1.8.9/docs/HANDOFF.md` §`## 3` item 5.
- Winner: BUILD-011.

**BUILD-012 — using the newer-Gradle cache / dead repositories offline** (Mekanism; 1.7.10→1.8.9)
- Failed because: hosts dead/http-only; Gradle 2.7 offline cannot use cache metadata written by a newer Gradle.
- Replaced by: `file://` local Maven mirror (`PORTING/localrepo`) + `--offline`.
- Definitive?: Conditional (machine/cache).
- Evidence: `mekanism/PORTING/PORTING_LOG.md` §`## BUILD-1`; `…/BUILD_AND_DEPLOY.md` §`## Environment`.
- Winner: BUILD-012.

**BUILD-013 — cofh API in `src/main/java` or in the `api` source set** (Mekanism; 1.7.10→1.8.9)
- Failed because: `api` cannot see `src/main/java` (compile fail); `api` output is not runtime/shipped (server `ClassNotFoundException`).
- Replaced by: dedicated `cofhapi` source set on both compile classpaths + `main.runtimeClasspath` + `jar.from`.
- Definitive?: Conditional (FG 2.1).
- Evidence: `mekanism/PORTING/PORTING_LOG.md` §`## BUILD-3`.
- Winner: BUILD-013.

**BUILD-014**: `None documented.`

**BUILD-015 — hand-written classic refmap; `@Shadow` expecting a refmap entry** (offhand; 1.9→1.8.9)
- Failed because: no compile-time annotation processor on Gradle 2.7; CleanMix 0.7.2 rejects classic owner-keyed refmaps (`Invalid REFMAP JSON`).
- Replaced by: refmap deleted, SRG-direct + `remap=false`.
- Definitive?: Conditional (CleanMix 0.7.2 / MixinBooter 11.17 / Gradle 2.7).
- Evidence: `offhand/build.gradle` lines 14–21; `offhand/PORTING_LOG.md` §`## M2` Failure 2.
- Winner: BUILD-015 / MIXIN-002.

**BUILD-016 — truncated build hash / unmarked superseded hashes / trusting a user report without confirming the deployed jar** (Refined Storage; Mekanism; all)
- Failed because: run tasks repack; multiple builds supersede; a "still broken" report may be a stale jar.
- Replaced by: full SHA-256 of built jar and Prism copy, asserted equal; confirm size/hash before diagnosing.
- Definitive?: Definitive (workflow).
- Evidence: `refined storage porting project/PORTING/STATE.md` §`## Slices 3+4a+4b evidence`; `mekanism/PORTING/BUILD_AND_DEPLOY.md` §`### Deploy receipt`.
- Winner: BUILD-016.

**BUILD-017 — treating dev-env log noise as build/smoke failures** (JEI; IC2; BuildCraft; AA; Thermal; 1.10.2/…→1.8.9)
- Failed because: FML binary-patch/signature, console-appender, AWT shutdown, and offline version-check `JsonSyntaxException` recur in every 1.8.9 FG dev run and are not mod defects.
- Replaced by: whitelist/exclude known noise; audit only unexplained errors.
- Definitive?: Definitive (1.8.9 offline FG dev environment).
- Evidence: `JEI/PORTING/PORTING_LOG.md` §`## Known bugs` items 10–11; `ic2 classic/HANDOFF.md` §`## 2`.
- Winner: BUILD-017.

**BUILD-018 — reusing the source AT verbatim across mapping sets** (JEI; 1.10.2→1.8.9)
- Failed because: AT entries reference SRG names that moved between `snapshot_20161111` and `stable_22`; `RenderItem.renderModel` moved package.
- Replaced by: mechanically re-derive the AT against `joined.srg`.
- Definitive?: Definitive (mapping change).
- Evidence: `JEI/PORTING/STATE.md` §`## Gates passed` Phase 2.
- Winner: BUILD-018 / MIXIN-014.

**BUILD-019 — trusting a brief's literal path / assuming a similarly-named Prism instance** (ActuallyAdditions; DartCraft; 1.11.2/1.5.2→1.8.9)
- Failed because: `modsmods` is never scanned by Prism; other `1.8.9*` instances are different.
- Replaced by: the single verified deploy target per port + hash check.
- Definitive?: Conditional (environment).
- Evidence: `actually additions/PORTING/PORTING_LOG.md` §`## SLICE 1`; `DartCraft-1.8.9/docs/HANDOFF.md` §`## 2`.
- Winner: BUILD-019.

**BUILD-020 — diagnosing "still broken" as a code bug without confirming deployed-jar identity** (Thermal; Refined Storage Tree B)
- Failed because: a build/deploy mismatch ships a jar that is not the verified one.
- Replaced by: re-deploy the freshly verified jar; require size/hash confirmation.
- Definitive?: Definitive (workflow); the RS drive-disk question remains **open** (BUILD-020, `06_UNRESOLVED_QUESTIONS.md`).
- Evidence: `thermal expansion classic/…/PORTING_LOG.md` §`## Copy B`; `refined storage porting project/PORTING/PORTING_STATUS.md` §`DRIVE DISKS STILL UNCONFIRMED`.
- Winner: BUILD-020 / BUILD-011/016.

**BUILD-021 — PowerShell/Windows scripting semantics** (Refined Storage; Thermal; DartCraft; AA)
- Attempted: `-eq` for case detection; global `String.Replace`; broad `world.`→`worldObj.` sweep; `Select-String -LiteralPath` with wildcards; multi-source `Copy-Item` to a missing dir; relying on `python3`; expecting `git status` to show case-only renames.
- Failed because: PowerShell case-insensitivity, substring collisions, wildcard rejection, silent misplacement, dead Store shim, case-insensitive FS.
- Replaced by: `-cne`; token maps; `Get-ChildItem` loop; `Join-Path`; `javap`/`jar`+`Get-FileHash`; `git rm --cached`+`git add -A`.
- Definitive?: Conditional (Windows/PowerShell).
- Evidence: `refined storage porting project/PORTING/PORTING_LOG.md` §`### Failure modes hit` (Slice 1/Slice 5).
- Winner: BUILD-021.

**BUILD-022**: `None documented as a failed attempt` (warning: Forge-patched secondary source tree is partially mapped and not buildable).

---

## 2. Models / Blockstates / Textures (`MODEL-`)

**MODEL-001 — `parent`+`elements` in one model; `"elements": []`** (BuildCraft; IC2; Thermal; IC2C; mixed→1.8.9)
- Failed because: `ModelBlock.Deserializer` throws `BlockModel requires either elements or parent, found both`; empty array also invalid.
- Replaced by: one role per file (geometry = elements-only; children = parent-only).
- Definitive?: Definitive (parser rule; 4 ports).
- Evidence: `buildcraft.md` §K.1; `thermal-expansion.md` §G (B-FRAME); `ic2-classic.md` §G.1.
- Winner: MODEL-001 / RENDER-017.

**MODEL-002 — `item/generated` / `item/handheld`; concluding the registry was wrong** (AA; AE1; OpenBlocks; RS; Thermal; IC2; DartCraft; Baubles)
- Failed because: `models/item/generated.json` does not exist on 1.8.9 (515 item JSONs, no generated/handheld) → missingno / huge-in-hand.
- Replaced by: `"parent": "builtin/generated"` + explicit `display`.
- Definitive?: Definitive.
- Evidence: `openblocks.md` §K; `ae1-189.md` §K; `baubles-friendlychests.md` §K.
- Winner: MODEL-002 / MODEL-018.

**MODEL-003 — `block/block` parent; bare `cube`** (OpenBlocks; IC2; AA)
- Failed because: `models/block/block.json` absent; bare `cube` not valid.
- Replaced by: `"parent": "block/cube"`.
- Definitive?: Definitive.
- Evidence: `openblocks.md` §K; `ic2-classic.md` §K.3; `actually-additions.md` §K.
- Winner: MODEL-003.

**MODEL-004**: `None documented beyond the general parent+elements mistake.`

**MODEL-005 — blockstate `"model"` with an explicit `block/` segment** (AE1; BuildCraft; AA)
- Failed because: Forge prepends `block/` → `models/block/block/foo.json` (missing).
- Replaced by: relative path `modid:foo`.
- Definitive?: Definitive (Forge rule).
- Evidence: `ae1-189.md` §K; `_HARVEST_knowledge.md` line 37; `buildcraft.md` §F.2.
- Winner: MODEL-005.

**MODEL-006**: `None documented beyond the initial incomplete file.`

**MODEL-007 — keying the bake installer on a model name / wrong registry name** (IC2; IC2C)
- Failed because: bakes are keyed by blockstate `ModelResourceLocation`; `"cable"` vs `"cableBlock"` installs nothing.
- Replaced by: install at the exact registered block + blockstate MRL.
- Definitive?: Definitive (1.8.9 bake key).
- Evidence: `ic2-classic.md` §K.3/§M; `…/RENDERING_MIGRATION.md` §Post-deploy regression fix.
- Winner: MODEL-007 / RENDER-005.

**MODEL-008 — default mapper for module-prefixed registry names; state mapper omitting a property** (BuildCraft; LP; IC2)
- Failed because: registry name ≠ clean asset domain; a missing property leaves states on the wrong model.
- Replaced by: client `IStateMapper` preserving all orientation properties.
- Definitive?: Definitive (Forge technique).
- Evidence: `buildcraft.md` §K.3/§M; `baubles-friendlychests.md` §K.
- Winner: MODEL-008.

**MODEL-009 — client-only members in common/force-loaded classes; eager `ModelResourceLocation`/`TextureAtlasSprite[]`** (Mekanism; IC2C; IC2)
- Failed because: `IStateMapper`/`ModelResourceLocation` are `@SideOnly(CLIENT)`; FML `SideTransformer` → `NoClassDefFoundError`.
- Replaced by: move client-only code into `ClientProxy`.
- Definitive?: Definitive (FML side-stripping).
- Evidence: `mekanism.md` §F/§K; `ic2-classic.md` §K.1.
- Winner: MODEL-009 / REG-001/002/003/006.

**MODEL-010 — wrong-case asset folder/domain; stitched-only sprite refs in item JSONs; multi-source `Copy-Item` into a missing dir** (EU; Mekanism; RS; IC2)
- Failed because: jar lookup is case-sensitive; stitcher walks only real texture files; `Copy-Item` misplaces files.
- Replaced by: lowercase asset tree under the lowercased modid; real files; per-file verified copy.
- Definitive?: Definitive (case-sensitive resource lookup; Windows hides it locally).
- Evidence: `extrautilities.md` §G; `mekanism.md` §G FIX-6/§K; `ic2-classic.md` §K.3.
- Winner: MODEL-010.

**MODEL-011 — assuming `IIcon`/`registerBlockIcons` drives stitching; expecting lazy model textures auto-stitched** (AE1; OpenBlocks; IC2; Thermal)
- Failed because: single atlas; only JSON-referenced textures are stitched; lazily-baked model textures bypass the walk.
- Replaced by: `TextureStitchEvent.Pre` (`TextureMap.registerSprite`).
- Definitive?: Definitive.
- Evidence: `openblocks.md` §K; `ae1-189.md` §K; `thermal-expansion.md` §K.
- Winner: MODEL-011 / RENDER-019.

**MODEL-012 — non-square sheets (64×32, 18×87); non-square machine textures** (BuildCraft; DartCraft; Thermal; EU)
- Failed because: the stitcher rejects "broken aspect ratio and not an animation".
- Replaced by: rescale/pad to square (nearest-neighbour row duplication) or `.png.mcmeta` if animated.
- Definitive?: Definitive.
- Evidence: `buildcraft.md` §K.1; `dartcraft.md` §K; `extrautilities.md` §K.
- Winner: MODEL-012 / RENDER-022.

**MODEL-013 — omitting `.png.mcmeta` on an animated strip** (Thermal; 1.5.2→1.8.9)
- Failed because: stitcher cannot tell an animated strip from a mis-sized static sprite (recurred `S2-F1-3`, `S3-F1-1`, `S6-F2-2`).
- Replaced by: `.png.mcmeta` with `{"animation":{}}`.
- Definitive?: Definitive.
- Evidence: `thermal-expansion.md` §K/§M.
- Winner: MODEL-013.

**MODEL-014 — registering the same texture file twice (via JSON and `TextureStitchEvent.Pre`, or two `ResourceLocation` objects)** (Thermal; 1.5.2→1.8.9)
- Failed because: `registerSprite` caches by string but looks up by object → first sprite orphaned (zero-area UVs, samples atlas (0,0)).
- Replaced by: register each file once; share one sprite object.
- Definitive?: Definitive (Forge).
- Evidence: `thermal-expansion.md` §K (`CF2-9`).
- Winner: MODEL-014 / RENDER-019.

**MODEL-015 — omitting `"forge_marker": 1` on a `custom` blockstate** (Thermal; 1.5.2→1.8.9)
- Failed because: vanilla parser drops `custom` → every fluid loaded as water.
- Replaced by: `"forge_marker": 1`.
- Definitive?: Definitive (Forge).
- Evidence: `thermal-expansion.md` §G (`S6-F1-3`).
- Winner: MODEL-015.

**MODEL-016 — spot-checking assets by eye** (AA; Mekanism; RS)
- Failed because: manual checks miss cases in a large registry→asset graph.
- Replaced by: automated asset linter (blockstates+models+textures+lang).
- Definitive?: Definitive (recommended gate).
- Evidence: `actually-additions.md` §K; `mekanism.md` §K; `refined-storage.md` §K (`L8.1`).
- Winner: MODEL-016.

**MODEL-017 — shipping lowercase `en_us.lang` (1.12+ convention)** (Baubles; 1.12.2→1.8.9)
- Failed because: 1.8.9 keys lang files by the exact case-sensitive UPPERCASE locale filename; lookup uses `en_US`.
- Replaced by: uppercase region filenames (23 files).
- Definitive?: Definitive.
- Evidence: `baubles-friendlychests.md` §K/§M.
- Winner: MODEL-017 / API-004.

**MODEL-018 — omitting `display`; copying 1.12.2 display numbers literally; keeping a custom `HeldBlockPerspective`** (AE1; OpenBlocks; RS; EU; IC2; BuildCraft; DartCraft; Thermal; Baubles)
- Failed because: absent `display` = identity transform; 1.12.2 wraps in `blockCenterToCorner` (absent on 1.8.9) so numbers do not transfer.
- Replaced by: vanilla 1.8.9 `display` block (verbatim from `iron_ingot`/`redstone`; block-item display for cubes).
- Definitive?: Definitive (frame conventions differ by version).
- Evidence: `refined-storage.md` §K; `openblocks.md` §K; `extrautilities.md` §K; `ic2-classic.md` §K.3.
- Winner: MODEL-018 / RENDER-018 / ITEM-014.

**MODEL-019 — scalar `"scale": 0.55`** (Thermal; 1.5.2→1.8.9)
- Failed because: 1.8.9 requires `display.<perspective>.scale` to be a JsonArray.
- Replaced by: `"scale": [0.55,0.55,0.55]`.
- Definitive?: Definitive.
- Evidence: `thermal-expansion.md` §G (`S1-F1`/`CF1-1`).
- Winner: MODEL-019.

**MODEL-020 — binding models in `init()`; using `@ObjectHolder` fields during preInit** (OpenBlocks; Baubles; DartCraft; Thermal)
- Failed because: the first bake runs in `Minecraft.startGame` before `init()`; `@ObjectHolder` injection runs after preInit.
- Replaced by: bind at end of preInit; use `GameRegistry.findItem` inside preInit.
- Definitive?: Definitive (1.8.9 timing; no `ModelRegistryEvent`).
- Evidence: `openblocks.md` §K; `baubles-friendlychests.md` §K; `dartcraft.md` §K.
- Winner: MODEL-020 / REG-004 / API-003.

**MODEL-021 — assuming a mesh definition alone registers the variant** (RS; Thermal)
- Failed because: item-model resolution needs the variant name in the `ModelBakery` map; a dynamic MRL not registered = missingno.
- Replaced by: `ModelBakery.registerItemVariants`/`addVariantName` for every mesh-returnable MRL (and remove stale registrations — see MODEL-027).
- Definitive?: Definitive.
- Evidence: `refined-storage.md` §F/§K (`MESH LESSON 2026-10-09`).
- Winner: MODEL-021.

**MODEL-022 — custom state mapper without preserving the `inventory` variant** (RS; 1.11.2→1.8.9)
- Failed because: a custom `StateMap` suppresses the default blockstate `inventory` variant → block-backed items missingno.
- Replaced by: ensure the item path resolves (registerItemVariants/explicit inventory mapping).
- Definitive?: Conditional (mechanism stated conceptually only — PARTIALLY_VERIFIED).
- Evidence: `refined-storage.md` §K.
- Winner: MODEL-022.

**MODEL-023 — declaring `bake(...)` returning `IBakedModel`** (RS; 1.11.2→1.8.9)
- Failed because: 1.8.9 `IModel.bake` returns `IFlexibleBakedModel`; the override broke.
- Replaced by: implement with the `IFlexibleBakedModel` return type.
- Definitive?: Definitive (1.8.9 signature).
- Evidence: `refined-storage.md` §F.
- Winner: MODEL-023.

**MODEL-024 — REJECTED theory: "`name#inventory` form breaks item-file lookup"** (OpenBlocks; RS; 1.11.2/1.12.2→1.8.9) — **REJECTED**
- Attempted: assume the `#inventory` MRL form breaks file lookup; a custom loader `accepts()` matching an unprefixed path.
- Failed because: the `#inventory` theory is **WRONG** — Forge's `ModelBakery.java.patch` strips `#.*` to `domain:item/path`; and `ForgeBlockStateV1.getBlockLocation` prepends `block/`, so an unprefixed `accepts()` never matched (silent vanilla fallback).
- Replaced by: rely on Forge's `#` stripping; match the `block/`-prefixed location (RS pointed blockstates at `disk_drive_smart`).
- Definitive?: Definitive for the disproven theory (explicitly marked WRONG by OpenBlocks) — but the **first-probe** file-lookup failure's exact cause remains **not established** (see `06_UNRESOLVED_QUESTIONS.md`).
- Evidence: `openblocks.md` §O lines 375–376; `refined-storage.md` §G.
- Winner: MODEL-024 (working half) / MODEL-021.

**MODEL-025**: `None documented beyond the missing flags/inset.` (workaround: `ao=false`, `uvLocked=false` + half-texel inset)

**MODEL-026 — comma-decimal JSON / UTF-8 BOM / missing `uv`** (BuildCraft; 1.5.2→1.8.9)
- Failed because: `JsonReader` rejects a leading BOM and non-dot decimals; a missing `uv` gets a wrong default.
- Replaced by: invariant-culture, BOM-free regeneration + explicit `uv` where needed.
- Definitive?: Definitive (parser).
- Evidence: `buildcraft.md` §F.2/§N (slice 10/11).
- Winner: MODEL-026.

**MODEL-027 — leaving a stale `registerItemVariants` beside a new live one; duplicate lang keys** (EU; BuildCraft)
- Failed because: two competing registrations for the same variants → regression; duplicate lang key flagged by audit (detail cause **not established**).
- Replaced by: remove the superseded registration; de-duplicate lang keys.
- Definitive?: Definitive (hygiene).
- Evidence: `extrautilities.md` §M (M12 fix round 7); `buildcraft.md` §F.3.
- Winner: MODEL-027.

---

## 3. Rendering / TESR / Baked models (`RENDER-`)

**RENDER-001 — converting a TESR to baked rendering for performance alone** (IC2C; static decision)
- Failed because: explicitly forbidden ("never convert a TESR to baked rendering for performance alone"); per-frame data cannot be read by a static model.
- Replaced by: static → baked; dynamic → TESR/smart model.
- Definitive?: Definitive (design rule).
- Evidence: `porting ic2c to 1.8.9 project/PORTING/RENDERING.md` §intro.
- Winner: RENDER-001.

**RENDER-002**: `None documented for this specific issue (the fix was direct).`

**RENDER-003 — inventing a normal blockstate model for a TESR-only block** (IC2; 1.7.10/1.10.2→1.8.9)
- Failed because: `builtin/entity` resolves to a nonexistent block model and warns per variant; TESR-only blocks ship no blockstate.
- Replaced by: `builtin/entity`/TEISR routing + a particle-carrier blockstate where particles are required.
- Definitive?: Definitive.
- Evidence: `ic2 classic/RENDERING_NOTES.md` #4; `openblocks.md` (Fan fix loop 2).
- Winner: RENDER-003.

**RENDER-004 — (A) moving facing/active into the block state (rejected as too large); initial baked-cable attempt** (IC2; 1.7.10→1.8.9)
- Failed because: option A touches every block/NBT/network/placement; baked cables broke in-game (→ RENDER-020).
- Replaced by: (B) `getExtendedState` + `ISmartBlockModel` with unlisted properties.
- Definitive?: Conditional (design choice; the baked-cable rejection is RENDER-020).
- Evidence: `ic2 classic/RENDERING_MIGRATION.md` §Our obstacle; `ic2 classic/M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase D.
- Winner: RENDER-004 / RENDER-020.

**RENDER-005 — wrong registry name / missing `registerBlock` / custom `StateMap` suppressing `inventory`** (IC2; RS; BuildCraft)
- Failed because: wrong MRL silently installs nothing; missing block registration → `ModelLoader.setCustomModelResourceLocation` NPE; StateMap removes the inventory variant.
- Replaced by: install at the exact blockstate MRL + register item variants for every mesh MRL.
- Definitive?: Definitive.
- Evidence: `ic2 classic/RENDERING_MIGRATION.md` §Post-deploy regression fix; `_audit/refined-storage.md` §K #3/#5/#6/#13.
- Winner: RENDER-005 / MODEL-007/021/022.

**RENDER-006 — porting newer-version GL code blindly / leaving entity lighting on for BLOCK quads** (BuildCraft; IC2; AA; EU)
- Failed because: the TESR pass runs with entity lighting ON; BLOCK quads expect it OFF; GL state leaks.
- Replaced by: `GlStateManager` + `push/popAttrib` + explicit `disableLighting`/alpha-cutout around each batch.
- Definitive?: Definitive.
- Evidence: `actually additions/PORTING/RENDERING.md` §Lighting/GL state; `ic2 classic/RENDERING_NOTES.md` #2.
- Winner: RENDER-006 (caching behaviour itself **not** documented — open).

**RENDER-007 — [limitation] OpenBlocks Fan's baked model + GL-yaw first approach** (OpenBlocks; 1.12.2→1.8.9)
- Failed because: detached blades / fixed facing; **root cause never isolated**.
- Replaced by: render-path replacement with FastTESR.
- Definitive?: Conditional (isolated case; mechanism unknown).
- Evidence: `openblocks/OpenBlocks-1.8.9/docs/ARCHITECTURE.md` `### Fan` fix loop 1 (cited in `03_rendering_tesr.md` RENDER-007 Limitations).
- Winner: RENDER-007 (FastTESR path).

**RENDER-008 — wrong vertex order + spurious `.normal()`; omitted 5th ITEM element (PADDING_1B)** (IC2; OpenBlocks)
- Failed because: BLOCK format is POSITION/COLOR/TEX/LIGHTMAP (no NORMAL) — `.normal()` overwrites POSITION; `UnpackedBakedQuad.Builder` throws "not enough data" when an element is missing.
- Replaced by: correct per-type element emission.
- Definitive?: Definitive (1.8.9 vertex formats).
- Evidence: `ic2 classic/RENDERING_NOTES.md` #1; `openblocks.md` Tank fix loop 3.
- Winner: RENDER-008.

**RENDER-009 — pre-shaded item quads double-darkened; `RenderItem` overwriting baked vertex colours** (EU; IC2; Thermal)
- Failed because: 1.8.9 has no per-quad diffuse opt-out; `RenderItem`/`LightUtil.renderQuadColor` overwrites baked colours.
- Replaced by: unshaded white item quads + `setQuadColored()`/`IColoredBakedQuad` (or tint index).
- Definitive?: Definitive (absence of the flag); the compensating mechanism is WORKAROUND.
- Evidence: `extrautilities-1.8.9/RENDERING.md` `## Spikes (M3)`/`## Drum (M15)`; `porting ic2c…/RENDERING.md` §Vertex rules.
- Winner: RENDER-009 / ITEM-011/016.

**RENDER-010**: `None documented.`

**RENDER-011 — porting only the base pass of a multi-pass renderer** (AE1; Thermal archive)
- Failed because: the source used `getRenderBlockPass()`/a second ISBRH pass; the sleeve/trim/fluid window was lost.
- Replaced by: reproduce both passes. AE1: 0.11 core + 0.18 sleeve; Thermal: `BakedMachineModel` SOLID base + TRANSLUCENT trim.
- Definitive?: Definitive (multi-pass lost).
- Evidence: `_audit/ae1-189.md` §G/§K/§M; `archive/thermal series/RENDERING.md` §R5/§R5b.
- Winner: RENDER-011.

**RENDER-012 — coplanar overlays / six nested coplanar cubes** (AE1; Thermal classic)
- Failed because: z-fighting; a transparent trim sprite drawn over the wrong face renders opaque.
- Replaced by: panel + overlay, or the source's measured epsilon; AE1 used an opaque composited front and half-texel inset.
- Definitive?: Conditional (depends whether the source was intentionally coplanar at eps=0).
- Evidence: `_audit/thermal-expansion.md` §G (`CF2-1`,`CF2-2`); `_audit/ae1-189.md` §G.
- Winner: RENDER-012.

**RENDER-013 — relying on a later-version superclass renderer fallback** (OpenBlocks; 1.12.2→1.8.9)
- Failed because: 1.8.9 gets no superclass fallback; the entity rendered missing.
- Replaced by: explicit vanilla `RenderXPOrb` binding registered during client preInit.
- Definitive?: Definitive (RenderManager snapshots the map at construction).
- Evidence: `openblocks.md` XP Shower.
- Winner: RENDER-013.

**RENDER-014 — dropping the third-person roll 170 for the drum (fix round 12)** (EU; 1.12.2→1.8.9)
- Failed because: the asymmetric held item renders inverted/unlit at roll 0 (`RendererLivingEntity` `scale(-1,-1,1)`); round 12 was superseded by round 13 which restored 170.
- Replaced by: roll 170 (asymmetric) / roll 0 (vertically symmetric, e.g. the drum).
- Definitive?: Conditional (empirical; intra-document contradiction `P4` — see `07_DOCUMENTATION_CONFLICTS.md`).
- Evidence: `extrautilities-1.8.9/RENDERING.md` `## Drum (M15)`; `_audit/extrautilities.md` §P4.
- Winner: RENDER-014 / ITEM-014.

**RENDER-015 — SOLID layer with a transparent-trim sprite; assuming per-layer alpha in baked JSON** (EU; Thermal; IC2C)
- Failed because: transparent texels render opaque on SOLID; baked JSON has no per-layer alpha.
- Replaced by: declare `getBlockLayer()=CUTOUT`/TRANSLUCENT; bake alpha into PNGs.
- Definitive?: Definitive.
- Evidence: `_audit/extrautilities.md` §K/§M (M4, M10a); `porting ic2c…/RENDERING.md` §Textures/UV.
- Winner: RENDER-015.

**RENDER-016 — first-attempt per-endpoint TESR for the laser beam** (ActuallyAdditions; 1.11.2→1.8.9)
- Failed because: `isGlobalRenderer()` absent → the TESR is frustum-culled; the beam vanished when its endpoint chunk left the frustum.
- Replaced by: `RenderWorldLastEvent` handler.
- Definitive?: Definitive (API absent); the replacement remains UNVERIFIED-CLIENT at the audited state.
- Evidence: `_audit/actually-additions.md` §G/§K/§M/O.
- Winner: RENDER-016 / TE-003.

**RENDER-017 — model-pipeline landmines** (IC2; AA; EU; OpenBlocks; BuildCraft; RS)
- Attempted: `item/generated`; `parent`+`elements`; `"elements": []`; `block/block`; scalar `scale`; 3D ItemBlock with no `display`.
- Failed because: engine parser/absent parents/identity transform.
- Replaced by: `builtin/generated`, `block/cube`, split files, no `multipart` (expand to `variants`), explicit `display`.
- Definitive?: Definitive.
- Evidence: `porting ic2c…/RENDERING.md` §landmines; `actually additions/PORTING/RENDERING.md`; `ic2 classic/RENDERING_NOTES.md` #6/#9.
- Winner: RENDER-017 (aggregates MODEL-001/002/003/019/018).

**RENDER-018 — copying 1.12.2 `item/generated`; copying `thirdperson_righthand` numbers literally (user-REJECTED); declaring vanilla block.json values in GUI/first/ground** (OpenBlocks; RS; EU; IC2; Thermal)
- Failed because: `item/generated` missing; 1.12.2 Forge wraps in `blockCenterToCorner` (frame shift absent on 1.8.9); stacking transforms shrinks the item.
- Replaced by: `builtin/generated` + vanilla 1.8.9 `display` (iron_ingot numbers); 3D block items declare only `thirdperson`.
- Definitive?: Definitive (frame conventions).
- Evidence: `openblocks.md` `ARCHITECTURE.md` item models; `extrautilities-1.8.9/RENDERING.md` `## Chandelier (M6)`, Drum M15 fix round 11.
- Winner: RENDER-018 / MODEL-018.

**RENDER-019 — assuming a smart-model piece's texture auto-stitches; registering the same texture twice** (OpenBlocks; Thermal)
- Failed because: lazily-baked models bypass the blockstate bake; duplicate registration orphans the first sprite.
- Replaced by: `TextureStitchEvent.Pre`; register each file once.
- Definitive?: Definitive.
- Evidence: `openblocks.md` Vacuum Hopper; `_audit/thermal-expansion.md` §K/§M.
- Winner: RENDER-019 / MODEL-011/014.

**RENDER-020 — baked cable migration prototype** (IC2 Classic; 1.7.10→1.8.9) — **REJECTED**
- Attempted: flag-gated prototype `e317d7d` — `CableExtendedState` + `CableBakedModel` transcribing the TESR's 7-case box tree into ITEM-format quads.
- Failed because: "the prototype broke things in-game" — **root cause not established in the documentation**.
- Replaced by: reverted via `c5bc977` (byte-identical to the approved batch-13 jar); verbs: keep the TESR. Later (2026-11-30) a fresh migration reusing the 1.10.2 backport's working `ISmartBlockModel` mechanism was accepted.
- Definitive?: **Not definitive** — explicitly "treat as an open question, not as a proof that baked cables cannot work."
- Evidence: `ic2 classic/M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase I; `ic2 classic/RENDERING_MIGRATION.md` §Slices/§Risks.
- Winner: RENDER-004/BUILD (second pass, `ISmartBlockModel`).

**RENDER-021 — tolerating the `RenderMachineOverlay` TESR flicker** (Thermal archive; 1.7.10→1.8.9)
- Failed because: a TESR draws after the chunk mesh and is momentarily out of sync during rebuild (F3+A).
- Replaced by: `BakedMachineModel` (ISmartBlockModel over ExtendedBlockState) in the chunk pipeline.
- Definitive?: Definitive (TESR frame-lag).
- Evidence: `archive/thermal series/RENDERING.md` §R5.
- Winner: RENDER-021.

**RENDER-022 — 64×32 sheets; missing `.png.mcmeta`** (Thermal; BuildCraft)
- Failed because: stitcher rejects non-square non-animated sprites.
- Replaced by: `.png.mcmeta` / square rescale.
- Definitive?: Definitive.
- Evidence: `_audit/thermal-expansion.md` §K/§M; `_audit/buildcraft.md` §K.1.
- Winner: RENDER-022 / MODEL-012/013.

---

## 4. Registration / Lifecycle / Events (`REG-`)

**REG-001**: `None documented for the class-level case.` (prohibited pattern: `@SideOnly(CLIENT)` class reachable on server)

**REG-002 — keeping client-only state-mapper field/method in a common `@ObjectHolder` class** (Mekanism; 1.7.10→1.8.9)
- Failed because: `ObjectHolderRegistry.findObjectHolders` calls `Class.forName(name,true,cl)` in preInit; any client-only member triggers the REG-001 failure.
- Replaced by: move registration to the client proxy.
- Definitive?: Definitive.
- Evidence: `mekanism/PORTING/API_DELTA.md` §`### Server path that force-loads mod classes`; `PORTING_LOG.md` §`## FIX-1`.
- Winner: REG-002.

**REG-003 — `@SideOnly(CLIENT)` on a static field with an initializer** (Mekanism; 1.7.10→1.8.9)
- Failed because: `SideTransformer` removes the field but not the `<clinit>` `putstatic` → `NoSuchFieldError`.
- Replaced by: move the fields (and the method using them) into a client-only class.
- Definitive?: Definitive.
- Evidence: `mekanism/PORTING/API_DELTA.md`; `PORTING_LOG.md` §`## FIX-2`.
- Winner: REG-003.

**REG-004 — reading an `@ObjectHolder` field during preInit** (Baubles; 1.12.2→1.8.9)
- Failed because: injection runs after preInit → the field is null.
- Replaced by: `GameRegistry.findItem(MODID,name)` inside preInit.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`## M3a`.
- Winner: REG-004.

**REG-005 — calling `World.getCombinedLight` directly** (BuildCraft; 1.5.2→1.8.9)
- Failed because: `IBlockAccess.getCombinedLight` is `@SideOnly(CLIENT)` and stripped on the server → `NoSuchMethodError`.
- Replaced by: a side-aware proxy (base returns 0; client override).
- Definitive?: Definitive.
- Evidence: `BuildCraft porting/…/API_DELTA.md` §`## Slice 7 behavioral notes` item 32.
- Winner: REG-005.

**REG-006 — eager `new ModelResourceLocation[5]` in a server-loaded class** (IC2 Classic; 1.10.2→1.8.9)
- Failed because: touches a client-only type during server class load → `NoClassDefFoundError`.
- Replaced by: `Object[]` + lazy construction inside client-only methods.
- Definitive?: Definitive.
- Evidence: `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` §`### 1.31`.
- Winner: REG-006.

**REG-007 — porting the 1.12.2 static-handler registration (`register(SomeHandler.class)`)** (Friendly Chests; 1.12.2→1.8.9)
- Failed because: `EventBus.register(Class)` inspects `Class` methods, finds no `@SubscribeEvent`, registers NOTHING silently.
- Replaced by: public constructor + instance `@SubscribeEvent` methods + `register(new ChestMigrationHandler())`.
- Definitive?: Definitive (1.8.9 EventBus).
- Evidence: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §`## Session 9`; corroboration `baubles/…/PORTING_LOG.md` §`## M2`.
- Winner: REG-007 / MIXIN-010.

**REG-008 — treating all events as one bus** (AE1; cross-cutting)
- Failed because: FML lifecycle events vs `MinecraftForge.EVENT_BUS` are distinct dispatch systems.
- Replaced by: route lifecycle via `@Mod.EventHandler`; gameplay handlers on `MinecraftForge.EVENT_BUS`.
- Definitive?: Definitive.
- Evidence: `archive/Applied Energistics 1/AE-1.8.9/PORTING/API_DELTA.md` §`## 3`.
- Winner: REG-008.

**REG-009 — keeping the 1.5.2 annotation set** (BuildCraft; Thermal; AE1; 1.5.2→1.8.9)
- Failed because: `FMLModContainer.gatherAnnotations` scans only `@Mod.EventHandler`.
- Replaced by: `@Mod.EventHandler` + matching `FML*Event` parameter.
- Definitive?: Definitive.
- Evidence: `BuildCraft porting/…/API_DELTA.md` §`## Slice 1 Verified Mappings`.
- Winner: REG-009.

**REG-010 — `private` `@Mod` class constructor** (Friendly Chests; 1.12.2→1.8.9)
- Failed because: FML `JavaAdapter` requires a public `@Mod` constructor.
- Replaced by: public constructor.
- Definitive?: Definitive.
- Evidence: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §`## Session 4`.
- Winner: REG-010.

**REG-011 — waiting for `RegistryEvent.Register`** (Baubles; AA; 1.12.2/1.11.2→1.8.9)
- Failed because: the registry event system is 1.9+ (verified absent).
- Replaced by: register during preInit via `GameRegistry`/`BlockBase#register()`.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`## M2`; `actually additions/PORTING/ASSUMPTIONS.md`.
- Winner: REG-011.

**REG-012 — subscribing to the nested `AttachCapabilitiesEvent.Item`** (Baubles; 1.12.2→1.8.9)
- Failed because: the nested-Item subscription never fires (mechanism unresolved).
- Replaced by: subscribe to the parent `AttachCapabilitiesEvent` + `instanceof Item` filter.
- Definitive?: **Conditional/unresolved** — the exact Item-vs-Entity asymmetry is "unresolved"; `ARCHITECTURE.md` says "provably never fires" (contradiction — see `07_DOCUMENTATION_CONFLICTS.md`).
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`### M2 fix 2`; `ARCHITECTURE.md` §adaptations item 3.
- Winner: REG-012 / ITEM-009 / TE-016.

**REG-013 — using `Capability.cast(x)`** (Baubles; 1.12.2→1.8.9)
- Failed because: 1.8.9 `Capability` has no `cast()` (verified absent).
- Replaced by: unchecked `(T)` cast.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`### Pre-verified for M2`.
- Winner: REG-013 / ITEM-010.

**REG-014 — mass rename without a remap table; conversely assuming a remap is needed when names are not changed** (ActuallyAdditions; 1.11.2/r26→1.8.9)
- Failed because: a mass rename orphans saved worlds without `FMLMissingMappings`; the docs also self-cancel the rename (`## Naming decision (REVOKED — user curates)`).
- Replaced by: keep r26 camelCase unless the user curates; if renaming, add an `FMLMissingMappingsEvent` table.
- Definitive?: **Unresolved policy** — remap was never implemented; contradiction with `FEATURE_LEDGER.md` row B1 (see `07_DOCUMENTATION_CONFLICTS.md`).
- Evidence: `actually additions/PORTING/API_DELTA.md` §`## 8`; `…/ASSUMPTIONS.md` §`## Naming decision (REVOKED…)`; `…/FEATURE_LEDGER.md` row B1.
- Winner: REG-014 / TE-014.

**REG-015 — `new ResourceLocation(modid,name)` registration; mixed-case names; assuming registry name == asset domain** (AA; BuildCraft; AE1; Thermal)
- Failed because: 1.8.9 uses `GameRegistry.registerBlock/registerItem`+`setRegistryName`; names must be lowercase or blockstates fail; module-prefixed ids differ from the asset domain.
- Replaced by: `GameRegistry`+`setRegistryName` lowercase + a client state mapper.
- Definitive?: Definitive.
- Evidence: `thermal expansion classic/…/SESSION_HANDOFF.md` §6; `BuildCraft porting/…/API_DELTA.md`.
- Winner: REG-015 / MODEL-008.

**REG-016 — `IForgeRegistryEntry`/`IForgeRegistry`/`GameRegistry.findRegistry`** (IC2 Classic; AA; 1.10.2/1.11.2→1.8.9)
- Failed because: 1.9+ APIs absent; 1.8.9 uses `RegistryNamespaced`/String `getRegistryName()`.
- Replaced by: resolve by String registry name (`findBlock`/`findItem`; `writeForgeEntry`/`readForgeRegistryEntry`).
- Definitive?: Definitive.
- Evidence: `porting ic2c…/API_DELTA.md` §`### 1.26`; `actually additions/PORTING/API_DELTA.md` §`## 8`/`## 9`.
- Winner: REG-016 / API-009.

**REG-017 — registering the same tile-entity class/id from two code paths** (Mekanism; upstream defect)
- Failed because: `GameRegistry.registerTileEntity` rejects a duplicate id; the client masked it via a proxy override that skipped the duplicates.
- Replaced by: remove the duplicate lines from `CommonProxy.registerSpecialTileEntities()`.
- Definitive?: Definitive (registration hazard).
- Evidence: `mekanism/PORTING/PORTING_LOG.md` §`## FIX-3`.
- Winner: REG-017 / TE-001.

---

## 5. Networking / Sync (`NET-`)

**NET-001**: `None documented for the API replacement itself.`

**NET-002 — running world/GUI mutations directly inside the network handler** (BuildCraft; DartCraft; AE1; Thermal; offhand)
- Failed because: 1.8.9 `IMessageHandler.onMessage` runs on the netty thread.
- Replaced by: schedule via `MessageContext.side` + `IThreadListener.addScheduledTask`.
- Definitive?: Definitive.
- Evidence: `BuildCraft porting/…/API_DELTA.md` §`## Slice 4 Verified Mappings`.
- Winner: NET-002 / NET-007.

**NET-003**: `None documented.` (1.7.10 has no server `addScheduledTask` → tick-drained queue)

**NET-004 — relying on chunk-load NBT alone / assuming no packet is needed** (XU; RS; AE1; BuildCraft; Thermal)
- Failed because: live changes are not carried; the client TE stays default.
- Replaced by: `getDescriptionPacket`/`onDataPacket` → `S35PacketUpdateTileEntity` + `markBlockForUpdate`.
- Definitive?: Definitive.
- Evidence: `extrautilities-1.8.9/PORTING_LOG.md` M3l/M15; `refined storage porting project/PORTING/PORTING_STATUS.md` §`## DRIVE RENDER FIX`.
- Winner: NET-004 / TE-004.

**NET-005 — sending a full capacity/energy value on a single progress bar** (Thermal classic/archive)
- Failed because: `sendProgressBarUpdate` carries a 16-bit short; values ≥ 65536 truncate.
- Replaced by: split into lo/hi 16-bit halves on separate bars, capacity first; reassemble client-side.
- Definitive?: Definitive (vanilla wire fact).
- Evidence: `archive/thermal series/ARCHITECTURE.md` §`### 13.3`; `thermal expansion classic/…/PORTING_LOG.md` `S6-D3`.
- Winner: NET-005 / GUI-005 / API-012.

**NET-006**: `None documented.` (sendUsePacket dropped — recorded as an unverified assumption; remains unproven.)

**NET-007 — mutating the live `GuiTeleporter` directly from the network handler and reading `Minecraft.currentScreen` off-thread** (Mekanism; 1.7.10→1.8.9)
- Failed because: `DATA_RESPONSE` handled on the netty thread while `initGui()` had not created the buttons → NPE `publicButton.enabled=false` → disconnect.
- Replaced by: `Minecraft.getMinecraft().addScheduledTask(...)`.
- Definitive?: Definitive.
- Evidence: `mekanism/PORTING/PORTING_LOG.md` §`## FIX-7`.
- Winner: NET-007 / GUI-003.

**NET-008 — reusing 1.5.2 numeric packet IDs as discriminators** (DartCraft; 1.5.2→1.8.9)
- Failed because: 1.5.2 IDs are not unique per class (ID 0 twice, ID 40 twice); discriminators must be globally unique per channel/type.
- Replaced by: fresh discriminators 0–14 + carry the legacy id as a payload field.
- Definitive?: Definitive (SimpleNetworkWrapper codec).
- Evidence: `DartCraft-1.8.9/docs/M03_FEASIBILITY.md` §2/§3.
- Winner: NET-008.

**NET-009 — assuming the server `writeToNBT` stream reaches the client live** (RS Tree B; 1.11.2→1.8.9)
- Failed because: 1.8.9 chunk packets carry only `writeToNBT`; the S35 handler never marks the block for re-render.
- Replaced by: persist derived state in `writeToNBT`/`readFromNBT` + `markBlockRangeForRenderUpdate` from `onDataPacket`.
- Definitive?: Definitive (1.8.9); drive-disk render user confirmation remains **unconfirmed**.
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`DISK-NBT SYNC FIX`/`DRIVE RENDER FIX`.
- Winner: NET-009 / TE-005.

**NET-010 — leaving client-only types in common/packet class signatures/fields** (Mekanism; 1.7.10→1.8.9)
- Failed because: force-loaded classes with client-only members crash the server; lazy resolution (RISK-1) is unverified.
- Replaced by: move client-only code into the client proxy.
- Definitive?: Definitive for the rule; RISK-1 candidates (`PartSidedPipe`/`Gas`/`InfuseType`) remain unverified.
- Evidence: `mekanism/PORTING/API_DELTA.md`; `PORTING_STATUS.md` P0-1/P0-2/RISK-1.
- Winner: NET-010 / REG-001/002/003.

---

## 6. Energy / Capabilities / Cross-Mod Compat (`ENERGY-`, `COMPAT-`)

**ENERGY-001 — cofh API in `src/main/java` or in the `api` source set** (Mekanism; 1.7.10→1.8.9)
- Failed because: compile fail on one side; runtime `ClassNotFoundException` on the other; built jar had 0 `cofh/*` classes.
- Replaced by: dedicated `cofhapi` source set.
- Definitive?: Conditional (FG 2.1).
- Evidence: `mekanism/PORTING/PORTING_LOG.md` §`## BUILD-3`.
- Winner: ENERGY-001 / BUILD-013.

**ENERGY-002**: `None documented.` (absent-API fact; direct substitution prescribed)

**ENERGY-003 — RS-B embedding RF `1.7.10R1.0.2` while relying on `EnergyStorage.setCapacity(int)`; TE-B reflection fallback** (RS Tree B; TE-B; 1.11.2/1.7.10→1.8.9)
- Failed because: AA's newer RF `1.8.9R1.2.0B1` wins the classpath and removed `setCapacity(int)` → `NoSuchMethodError`.
- Replaced by: `EnergyStorageAdv` decoupled from cofh (`RS-B`), own subclass (`TE-B`) — but TE-B's docs describe **two different fixes** (reflection vs subclass) for the same symptom.
- Definitive?: Conditional (classpath-winner ordering asserted, not shown with a dump); the TE-B fix is **unresolved/contradictory** (see `07_DOCUMENTATION_CONFLICTS.md`).
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`RF SKEW FIX`; `archive/thermal series/ThermalExpansion-1.8.9/FIX_SUMMARY.md`.
- Winner: ENERGY-003 / ENERGY-010.

**ENERGY-004 — declaring only `IEnergyHandler`** (RS Tree B; 1.11.2→1.8.9)
- Failed because: the winning AA RF copy inverts the hierarchy (`Handler extends Connection; Receiver/Provider extend Handler`), so `instanceof IEnergyReceiver` is false.
- Replaced by: declare `IEnergyHandler`, `IEnergyReceiver`, and `IEnergyProvider`.
- Definitive?: Conditional (classpath dependency); retest pending.
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`RF SINK FIX`.
- Winner: ENERGY-004 / COMPAT-008.

**ENERGY-005 — `getField()`-based reflection fallback (WORKAROUND)** (Thermal Copy B; 1.7.10→1.8.9)
- Failed because: `getField()` returns only public members; `EnergyStorage.capacity`/`energy` are protected → the fallback silently failed.
- Replaced by: `getDeclaredField()`+`setAccessible(true)` (workaround). The same port's `PORTING_STATUS.md` §6 credits a different `EnergyStorageAdv` subclass fix.
- Definitive?: Conditional (Java reflection behaviour is definitive; the fix's authority is contradicted).
- Evidence: `archive/thermal series/ThermalExpansion-1.8.9/FIX_SUMMARY.md` §`Issue`/§`Root Cause`.
- Winner: ENERGY-005 / ENERGY-010 (contradiction).

**ENERGY-006**: `None documented.`

**ENERGY-007 — reading the player inventory via `player.getCapability(ITEM_HANDLER_CAPABILITY)`; labelling the whole capability API "UNVERIFIED"** (RS Tree B; 1.11.2→1.8.9)
- Failed because: 1.8.9 Forge registers but never attaches the player item-handler capability → always null; `insertItem` null-guards silently.
- Replaced by: `new PlayerMainInvWrapper(player.inventory)`; the capability-API "UNVERIFIED" risk was never explicitly closed.
- Definitive?: Definitive for player attachment; the blanket UNVERIFIED risk remains open.
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`GRID SHIFT-PULL FIX`; `…/STATE.md` §`Top 5 risks`.
- Winner: ENERGY-007 / GUI-006 / TE-016.

**ENERGY-008**: `None documented.`

**ENERGY-009 — earlier worry that shipping a second `buildcraft.api.power` copy would "collide"** (Thermal Copy A; 1.5.2→1.8.9)
- Attempted: keep a private namespace (`S1-D1`) instead of the real `buildcraft.api.power` package "because it would collide".
- Failed because/reversed: `S2-D7` — "the collision fear was unfounded … The shaded `buildcraft.api.power` types are back."
- Replaced by: ship the subset under the real `buildcraft.api` namespace (share one interface identity).
- Definitive?: Definitive (design correction; both statements retained in the log — contradiction `P4` in `_audit/thermal-expansion.md`).
- Evidence: `thermal expansion classic/…/PORTING_LOG.md` `S1-D1`/`S2-D7`; `…/API_DELTA.md` §`Energy`.
- Winner: ENERGY-009.

**ENERGY-010 — subclassing the cofh `EnergyStorage` base directly** (RS Tree B; AA; TE-B)
- Failed because: the base class varies across RF versions (ENERGY-003); compile-time coupling breaks under the winning copy.
- Replaced by: local `EnergyStorageAdv` with identical capacity/transfer math + `"Energy"` NBT; interface-only RF interop.
- Definitive?: Definitive (pattern); implementations are independent, transfer not assumed.
- Evidence: `refined storage porting project/PORTING/ARCHITECTURE.md` §3; `actually additions/PORTING/ARCHITECTURE.md` item 2; `archive/thermal series/PORTING_STATUS.md` §6.
- Winner: ENERGY-010.

**COMPAT-001 — leaving `etc/core/dependancies.info`** (Mekanism; 1.7.10→1.8.9)
- Failed because: CodeChicken DepLoader tried a stale ForgeMultipart auto-download containing an unresolved `[:]` token.
- Replaced by: delete the descriptor.
- Definitive?: Definitive (stale descriptor).
- Evidence: `mekanism/PORTING/PORTING_LOG.md` §`FIX-4`.
- Winner: COMPAT-001.

**COMPAT-002 — dropping StorageDrawers (Tree B); stale "DROPPED" in Tree A `ARCHITECTURE.md`** (RS A/B)
- Failed because/reversed: Tree A restored the integration (M09) after the initial drop.
- Replaced by: vendor `com.jaquadro` API + restore drawer branches, with a generic handler fallback.
- Definitive?: Conditional (design reversal); the ARCHITECTURE "DROPPED" text is stale (contradiction `P2`).
- Evidence: `refined storage/refined storage 1.8.9/PORTING_LOG.md` §`M09`; `refined storage porting project/PORTING/FEATURE_LEDGER.md` L7.6.
- Winner: COMPAT-002.

**COMPAT-003**: `None documented.` (deliberate MFR DSU exclusion — Definitive (design))

**COMPAT-004 — initial DROP of JEI/Tesla/MCMultiPart/OpenComputers** (RS A/B; AA; DartCraft)
- Failed because/reversed: JEI was restored 2026-10-09 as a soft dependency; the stale drop rows remain.
- Replaced by: soft-dep with lazy `Loader.isModLoaded("JEI")` guards, pinned JEI 2.28, never bundled.
- Definitive?: Conditional (design reversal; stale rows are contradictions — `refined-storage.md` §Q item 6).
- Evidence: `refined storage porting project/PORTING/DEPENDENCIES.md`; `refined storage/…/PORTING_LOG.md` §`M07`.
- Winner: COMPAT-004.

**COMPAT-005 — keeping the "soft-dep vs stub" question open (defaulted, not confirmed)** (RS Tree B; AA; DartCraft)
- Failed because: the keep-vs-stub decision was defaulted, not confirmed; APIs absent on 1.8.9 cannot compile/link.
- Replaced by: drop the unavailable integrations (Tesla/MCMultiPart/OC/CommonCapabilities); AA uses RF.
- Definitive?: Conditional (user decision not explicitly confirmed — RS-B audit §O item 12).
- Evidence: `refined storage porting project/PORTING/ASSUMPTIONS.md` §`Open blocking questions` item 7; `actually additions/PORTING/API_DELTA.md` §5.
- Winner: COMPAT-005.

**COMPAT-006 — registering BC tile classes that reference BuildCraft types directly** (DartCraft; 1.5.2→1.8.9)
- Failed because: `NoClassDefFoundError: TileForceEngineBC` when BC is absent.
- Replaced by: move BC references into `BCCompatTiles`; guard every integration with `Loader.isModLoaded(...)`; reflective/no-op bodies, try-caught.
- Definitive?: Definitive (JVM class-resolution); "reflection drift" remains an unverified risk.
- Evidence: `DartCraft-1.8.9/docs/PORTING_LOG.md` §`2026-12-03 — M12 Phase B`; `…/M12_FEASIBILITY.md`.
- Winner: COMPAT-006.

**COMPAT-007**: `None documented.` (vendoring deliberate; Tinkers' earlier Maven wiring marked "SUPERSEDED" — contradiction `P2`.)

**COMPAT-008 — embedding RF then subclassing/calling version-specific concrete members or a version-specific hierarchy** (RS Tree B vs AA)
- Failed because: FQN resolves to one class object (first copy on classpath wins).
- Replaced by: decouple local storage (`EnergyStorageAdv`) + implement all counterparty-tested interfaces + keep interop through stable interfaces.
- Definitive?: Conditional (classpath ordering asserted, not dumped).
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`RF SKEW FIX`/`RF SINK FIX`; `thermal expansion classic/…/API_DELTA.md` §`Energy`.
- Winner: COMPAT-008 / ENERGY-003/004/010.

**COMPAT-009**: `None documented.` (deliberate scope exclusion — Definitive (design))

---

## 7. TileEntities / World & Saved Data (`TE-`)

**TE-001**: `None documented.` (duplicate TE registration hazard; see REG-017)

**TE-002 — over-broad `oldState.getBlock() != newState.getBlock()` `shouldRefresh`** (Mekanism; Friendly Chests; 1.7.10/1.12.2→1.8.9)
- Failed because: an upgrade changes a property of the same block → false → client keeps the stale TE → `ArrayIndexOutOfBoundsException` on sync / GUI cast failure.
- Replaced by: `shouldRefresh` also true when a stored identity property changes (excluding `facing`/`active`/`recipe`), plus the `TileEntityMessage` sync.
- Definitive?: Definitive (state-only change case); Friendly Chests' own item remained open at audit time.
- Evidence: `mekanism/PORTING/PORTING_LOG.md` §`## FIX-8`; `Friendly-Chests-1.8.9/docs/KNOWN_ISSUES.md` item 5.
- Winner: TE-002.

**TE-003 — first attempt per-endpoint TESR for the laser beam** (ActuallyAdditions; 1.11.2→1.8.9)
- Failed because: a 1.8.9 TESR is frustum-culled; `isGlobalRenderer()` absent; the beam vanished when its endpoint left the frustum.
- Replaced by: `RenderWorldLastEvent` handler.
- Definitive?: Definitive; replacement UNVERIFIED-CLIENT.
- Evidence: `actually additions/PORTING/PORTING_LOG.md` §`## SLICE 2b` item 2.
- Winner: TE-003 / RENDER-016.

**TE-004**: `None documented for the description-packet path itself.`

**TE-005**: `None documented (the misdiagnoses around it — E/W orientation swap — were separate and reverted).`

**TE-006**: `None documented.`

**TE-007 — using `getWorldTime()` for interval math** (BuildCraft; LP plan; also Thermal; 1.5.2→1.8.9)
- Failed because: `getWorldTime()` is time-of-day (frozen/wrapping); intervals need the monotonic `getTotalWorldTime()`.
- Replaced by: `getTotalWorldTime()`.
- Definitive?: Definitive.
- Evidence: `BuildCraft porting/…/evidence/slice8b_client_fixes.txt` FIX 3.
- Winner: TE-007 / API-013.

**TE-008 — gating on `FMLCommonHandler.getSide()` (physical side)** (AE1; 1.5.2→1.8.9)
- Failed because: in single-player the physical side is CLIENT → server-only logic did not run (grid stayed at 0 while all smokes passed).
- Replaced by: thread-based `getEffectiveSide()`.
- Definitive?: Definitive.
- Evidence: `ae1/AE-1.8.9/PORTING/STATE.md` §`Root-cause fix 3b-4`.
- Winner: TE-008 / API-015.

**TE-009**: `None documented for the guard itself.` (unguarded neighbour probing in `validate()` → `StackOverflowError`)

**TE-010**: `None documented.`

**TE-011 — [limitation] OpenBlocks tank's default break path dropping an empty tank** (OpenBlocks; 1.12.2→1.8.9)
- Failed because: the world TE lookup inside `getDrops` observed nothing; **cause unknown statically**.
- Replaced by: WORKAROUND — `harvestBlock` stashes the live TE NBT, `getDrops` prefers the stash.
- Definitive?: Not definitive — root cause unknown statically; the fix is a robust workaround.
- Evidence: `openblocks/OpenBlocks-1.8.9/docs/PORTING_LOG.md` §`## 2026-09-12 — Feature: Tank (fix loop 6 …)`.
- Winner: TE-011 / ITEM-013.

**TE-012 — registering the same TE twice; forgetting a base TE registration** (Mekanism; IC2)
- Failed because: duplicate id → `IllegalArgumentException`; unregistered base TE → NBT save failure.
- Replaced by: preserve registry names; register every TE class (base and subclass).
- Definitive?: Definitive.
- Evidence: `mekanism/PORTING/PORTING_LOG.md` §`FIX-3`; `porting ic2c…/PORTING/AUDIT.md` §`Fixed by this audit` #8.
- Winner: TE-012 / TE-020.

**TE-013 — returning a constant from `getMetaFromState`; reading `getBlockMetadata()` on the client** (Thermal Copy B; Friendly Chests; AA)
- Failed because: non-bijective mapping collapses 8 states onto one id (chunk corruption); client `getBlockMetadata()` is render-stripped (TYPE bits removed).
- Replaced by: bijective 0–7 mapping; read the raw `tile.blockMetadata` via an access transformer (`TileEntity.field_145847_g`).
- Definitive?: Definitive.
- Evidence: `_audit/thermal-expansion.md` §G (`B-INV`); `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §`Session 6`.
- Winner: TE-013 / MIXIN-011.

**TE-014**: `None documented as a runtime failure.` (policy contradiction — see REG-014 / `07_DOCUMENTATION_CONFLICTS.md`)

**TE-015**: `None documented.`

**TE-016 — assuming `player.getCapability(ITEM_HANDLER_CAPABILITY)` returns a handler; subscribing nested `AttachCapabilitiesEvent.Item`** (RS Tree B; Baubles)
- Failed because: capability registered but not attached to players; nested-Item subscription never fires.
- Replaced by: `PlayerMainInvWrapper(player.inventory)`; parent-event subscription + `instanceof Item` filter.
- Definitive?: Definitive for player attach; nested-Item mechanism unresolved.
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`GRID SHIFT-PULL FIX`; `baubles/Baubles 1.8.9/PORTING_LOG.md` §`M2 fix 2`.
- Winner: TE-016 / ENERGY-007 / REG-012 / ITEM-009.

**TE-017**: `None documented for the final fix.` (ghost tile auto-created by `Chunk.setBlockState`; fixed by purge + `updateContainingBlockInfo()`)

**TE-018 — overriding `validate()` without `super.validate()`** (EU; 1.7.10→1.8.9)
- Failed because: `tileEntityInvalid` not cleared.
- Replaced by: call `super.validate()` (labelled DEVIATION).
- Definitive?: Definitive.
- Evidence: `extrautilities-1.8.9/PORTING_LOG.md` §`## Milestone 1` item 8 / §`## Milestone 11` item 1.
- Winner: TE-018.

**TE-019 — direct external access to `TileEntity.worldObj`** (LP plan; 1.5.2→1.8.9)
- Failed because: `worldObj` is `protected` on 1.8.9; external access must use `getWorld()`.
- Replaced by: `getWorld()`.
- Definitive?: Definitive (API fact).
- Evidence: `lp/LP_1.8.9_PORT_DELTA.md` §1 S9.
- Winner: TE-019.

**TE-020**: `None documented.` (missing base-TE registration → NBT save failure; see TE-012)

---

## 8. Mixins / ASM / Access Transformers / Coremods (`MIXIN-`)

**MIXIN-001 — hand-writing a classic owner-keyed refmap; the upstream `annotationProcessor`+RetroFuturaGradle path** (offhand; 1.9→1.8.9)
- Failed because: no compile-time AP on Gradle 2.7; the hand-traced refmap was later rejected at boot.
- Replaced by: compile against a machine-local MixinBooter jar; SRG-direct, refmap-less, `remap=false`.
- Definitive?: Conditional (Gradle 2.7/FG 2.1/CleanMix 0.7.2).
- Evidence: `offhand/PORTING_LOG.md` §M2 item 1; `offhand/build.gradle` lines 13–21.
- Winner: MIXIN-001 / BUILD-015.

**MIXIN-002 — shipping a classic-format owner-keyed refmap** (offhand; 1.9→1.8.9) — **failed approach (backend-rejected)**
- Failed because: CleanMix 0.7.2 expects the mixin-keyed format → `Invalid REFMAP JSON … Expected a string but was BEGIN_OBJECT`.
- Replaced by: delete the refmap; SRG-direct + `remap=false`.
- Definitive?: Conditional (CleanMix 0.7.2); the "refmap field entry is load-bearing" note is a retained contradiction (see `07_DOCUMENTATION_CONFLICTS.md`).
- Evidence: `offhand/PORTING_LOG.md` §M2 Failure 2 (crash-2026-09-27_00.40.55).
- Winner: MIXIN-002.

**MIXIN-003**: `None documented for this specific fact.` (incorrect conclusion that the refmap field entry is load-bearing → subsumed by MIXIN-002)

**MIXIN-004 — `@Invoker`/`@Accessor` on a superclass member** (offhand; 1.9→1.8.9)
- Failed because: accessors resolve only members declared in the target class; `func_75146_a` lives in `Container`.
- Replaced by: a second mixin on the superclass exposing the member via an interface; call through the interface.
- Definitive?: Definitive (Mixin rule, proven by apply failure).
- Evidence: `offhand/PORTING_LOG.md` §M4 Failure (crash-2026-09-27_01.44.51).
- Winner: MIXIN-004 / ITEM-005 / GUI-007.

**MIXIN-005 — a mixin extending its own target** (offhand; 1.9→1.8.9)
- Failed because: startup crashes (recurring, "Two startup crashes"). Root cause **not established in the documentation**; the "never extend the target" rule is empirical.
- Replaced by: never extend the target; extend the target's superclass if needed (`MixinGuiInventory extends GuiContainer`), later removed in favour of `MixinGuiScreen + OffhandGuiAccess`.
- Definitive?: Conditional/empirical (undocumented mechanism).
- Evidence: `offhand/PORTING_LOG.md` §M5 first bullet; `offhand/ARCHITECTURE.md` §1.8.9 adaptations.
- Winner: MIXIN-005.

**MIXIN-006 — setting the mixin config `package` to the whole mod package** (offhand; 1.9→1.8.9)
- Failed because: Mixin claimed ownership of `com.wassi.offhand.*` → `IllegalClassLoadError` blocked FML from loading the mod classes.
- Replaced by: dedicated subpackage `com.wassi.offhand.mixin`.
- Definitive?: Definitive (Mixin package ownership); the exact mechanism is inferred by the author (open).
- Evidence: `offhand/PORTING_LOG.md` §M2 first Failure (crash-2026-09-27_00.38.50).
- Winner: MIXIN-006.

**MIXIN-007 — `MixinConfigs` pointing at a package covering the mod classes; running without MixinBooter** (offhand)
- Failed because: the first is MIXIN-006; without MixinBooter the mixin never applies → `ClassCastException: InventoryPlayer cannot be cast to OffhandInventoryAccess`.
- Replaced by: manifest `MixinConfigs` + hard `required-after:mixinbooter` + client-only config section.
- Definitive?: Definitive.
- Evidence: `offhand/build.gradle` lines 53–60; `offhand/PORTING_LOG.md` §M2 crash-2026-09-27_00.51.22.
- Winner: MIXIN-007.

**MIXIN-008 — casting to the `@Mixin` class to reach the added field/interface** (offhand; 1.9→1.8.9)
- Failed because: at runtime the mixin body is merged into the vanilla class; the mixin class is not the runtime type → `ClassCastException`.
- Replaced by: an interface (`OffhandInventoryAccess`) implemented by the mixin; avoid `<init>` injection.
- Definitive?: Definitive (Mixin runtime model).
- Evidence: `offhand/PORTING_LOG.md` §M2 item 4; `offhand/ARCHITECTURE.md`.
- Winner: MIXIN-008.

**MIXIN-009**: `None documented as attempted` (deliberate: per-mod transformers for post-1.8.9 mods have no targets).

**MIXIN-010 — Session 8 pairing rewrite on a false premise; Session 10 contaminated-fixture investigation** (Friendly Chests; 1.12.2→1.8.9)
- Failed because: the fixer had never run at all (`register(Class)` registered nothing); debugging layered on a false premise; the fixture was contaminated.
- Replaced by: instance `@SubscribeEvent` registration (`register(new ChestMigrationHandler())`).
- Definitive?: Definitive (registration bug).
- Evidence: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §`Session 8`/§`Session 9`/§`Session 10`.
- Winner: MIXIN-010 / REG-007.

**MIXIN-011 — reading `tile.getBlockMetadata()` on the client** (Friendly Chests; 1.12.2→1.8.9)
- Failed because: the client returns render-stripped meta (TYPE bits removed) → the adjacency check always decoded SINGLE.
- Replaced by: AT-widen `TileEntity.field_145847_g` and read `tile.blockMetadata`.
- Definitive?: Definitive.
- Evidence: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §`Session 6`.
- Winner: MIXIN-011 / TE-013.

**MIXIN-012 — matching coremod transformers on MCP/SRG names only** (1.8.9fix; held-item coremod)
- Failed because: `IClassTransformer`s run before FML runtime deobfuscation → an MCP/SRG matcher finds nothing on production (Notch) bytes; silently skipped everything.
- Replaced by: a triple-namespace matcher (MCP/SRG/obf) with always-on outcome logging. The feature was later removed (MIXIN-013).
- Definitive?: Definitive (FML launch pipeline); the exact "harvested Mojang-stable names" mechanism is summarised only.
- Evidence: `1.8.9fix/docs/CHANGELOG.md` §1.0.0 `Coremod production fix`; `CHECKPOINTS.md` §2026-09-18.
- Winner: MIXIN-012 (then removed).

**MIXIN-013 — continued geometry sealing v1→v9; the depth-clamp theory** (1.8.9fix)
- Failed because: the dark-seam-vs-gap trade could not be resolved inside baked quads; each fix "bought a new artifact"; the depth-clamp theory caused coplanar z-fight flicker and was reverted. Baseline without the mod shows the same gaps (pre-existing pipeline look).
- Replaced by: remove the coremod entirely; event-only fixes.
- Definitive?: Definitive (design/scope outcome).
- Evidence: `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 REMOVED; `…/CHANGELOG.md` §1.0.0.
- Winner: MIXIN-013.

**MIXIN-014 — assuming field SRGs needed changing; docs "6 entries"** (JEI; 1.10.2→1.8.9)
- Failed because/revealed: field SRGs were identical (`field_146999_f` etc.); only the two `RenderItem` method entries needed repathing; the actual file has 7 rules vs 6 documented.
- Replaced by: re-derive against `stable_22` (4 field entries verbatim + 1 `GuiTextField` field + 2 `RenderItem` methods = 7 rules); `renderModel` is private, so the AT is load-bearing.
- Definitive?: Definitive (mapping/package move); the 6-vs-7 count discrepancy remains unresolved in the docs.
- Evidence: `JEI/JEI-1.8.9/src/main/resources/jei_at.cfg`; `JEI/PORTING/API_DELTA.md` §B; `jei.md` §P item 4.
- Winner: MIXIN-014 / BUILD-018.

**MIXIN-015**: `None documented.`

**MIXIN-016 — relocating client-only code only partially / relying on annotations alone** (Mekanism/IC2 source)
- Failed because: partial relocation or annotation-only leaves the client-only type reachable at class load.
- Replaced by: move client-only code into client proxy classes rather than annotate.
- Definitive?: Definitive (FML `SideTransformer`).
- Evidence: `mekanism/PORTING/API_DELTA.md`; `mekanism.md` §I.
- Winner: MIXIN-016 / REG-001/002/003.

---

## 9. Items / Inventory / Equipment (`ITEM-`)

**ITEM-001**: `None documented as attempted; the project explicitly chose additive storage from the start.`

**ITEM-002**: `None documented as attempted.` (the unified index was never attempted; deferred)

**ITEM-003**: `None documented as attempted.`

**ITEM-004 — [limitation] one-off invisible offhand death drops until relog** (offhand; 1.9→1.8.9)
- Failed because: mechanism **not found** ("no mechanism found").
- Replaced by: transient, closed with no fix; `copyInventory` clone accepted on code-equivalence only.
- Definitive?: Not definitive (transient, unexplained).
- Evidence: `offhand-189fix.md` §F/§O.
- Winner: ITEM-004 (partial; clone not runtime-verified).

**ITEM-005 — `@Invoker`/`@Accessor` on a superclass member** (offhand; 1.9→1.8.9)
- Failed because: accessors resolve only target-class members; `func_75146_a` lives in `Container`.
- Replaced by: `MixinContainer` + `OffhandContainerAccess` interface forwarder.
- Definitive?: Definitive.
- Evidence: `offhand-189fix.md` §G.
- Winner: ITEM-005 / MIXIN-004 / GUI-007.

**ITEM-006 — multiple first-person probe builds; a vacuous diagnostic control; a mixin extending its own target** (offhand; 1.9→1.8.9)
- Failed because: wrong SRG field (`field_78450_g` vs `field_78453_b`); the vanilla 1.8.9 hand chain is right-hand-only; the extends-self mixin caused two startup crashes. Exact first-person placement root cause **not established**.
- Replaced by: third person via the mirrored vanilla chain + `heldItemLeft=1`; first person camera-attached (deviation).
- Definitive?: Conditional (first-person root cause unknown; M5 in progress).
- Evidence: `offhand-189fix.md` §G/§F/§H (builds `E2F92373`…`2F3A5BCE`…).
- Winner: ITEM-006.

**ITEM-007**: `None documented.` (deferred coverage gap — UNVERIFIED)

**ITEM-008**: `None documented.`

**ITEM-009 — subscribing directly to the nested `AttachCapabilitiesEvent.Item`** (Baubles; 1.12.2→1.8.9)
- Failed because: the nested-Item subscription never fires (mechanism unresolved).
- Replaced by: parent `AttachCapabilitiesEvent` + `instanceof Item` filter.
- Definitive?: Conditional/unresolved (contradiction: "provably never fires" vs "unresolved").
- Evidence: `baubles-friendlychests.md` §K/§P.
- Winner: ITEM-009 / REG-012 / TE-016.

**ITEM-010 — using `capability.cast(...)`** (Baubles; 1.12.2→1.8.9)
- Failed because: 1.8.9 has no `cast()`.
- Replaced by: unchecked `(T)` cast.
- Definitive?: Definitive.
- Evidence: `baubles-friendlychests.md` §K.
- Winner: ITEM-010 / REG-013.

**ITEM-011 — relying on baked per-vertex colours; baking alpha per layer** (Thermal; EU; RS)
- Failed because: `RenderItem.renderQuads` overwrites baked vertex colours via `LightUtil.renderQuadColor`; baked JSON has no per-layer alpha.
- Replaced by: `setQuadColored()`/`IColoredBakedQuad` or tint-index shading; bake alpha into PNGs.
- Definitive?: Definitive.
- Evidence: `extrautilities.md` §K; `thermal-expansion.md` §K/§G.
- Winner: ITEM-011 / RENDER-009 / ITEM-016.

**ITEM-012**: `None documented beyond the assumption.` (wrong tint from `getColorFromItemStack`; fix = negative sentinel)

**ITEM-013 — `stack.isEmpty()`/`ItemStack.EMPTY`; direct `stackTagCompound` access; expecting pickups to merge into the offhand** (Thermal; Baubles; offhand; OpenBlocks)
- Failed because: 1.8.9 has no `EMPTY`/`isEmpty()` (empty = `null`); `stackTagCompound` is private; additive storage is not covered by `storeItemStack`.
- Replaced by: accessors, null-guards, `"Items"`/`"Size"` keys; offhand pickup-merge deferred.
- Definitive?: Definitive for the API facts; offhand pickup-merge UNVERIFIED (deferred).
- Evidence: `thermal-expansion.md` §K; `baubles-friendlychests.md` §K; `offhand-189fix.md` §H; `openblocks.md` §G.
- Winner: ITEM-013 / API-002/011.

**ITEM-014 — `display.thirdperson.rotation` roll 0** (EU; 1.12.2→1.8.9)
- Failed because: asymmetric full blocks render upside-down/mirrored under `scale(-1,-1,1)`.
- Replaced by: roll 170 for asymmetric blocks; roll 0 for vertically symmetric (drum). The rule is empirical.
- Definitive?: Conditional (empirical; `P4` contradiction — see `07_DOCUMENTATION_CONFLICTS.md`).
- Evidence: `extrautilities.md` §G/§K; `_HARVEST_crosscut.md` line 468.
- Winner: ITEM-014 / RENDER-014.

**ITEM-015 — render type 2 for a machine block; double-applying the 0.375 hand scale** (AE1; IC2; Thermal)
- Failed because: `LayerHeldItem` special-cases render type 2 (chest path) and scales 0.375.
- Replaced by: render type 3 (or -1) + `canRenderInLayer()==false`; do not re-apply the scale.
- Definitive?: Definitive.
- Evidence: `ae1-189.md` §K; `ic2-classic.md` §K.3; `thermal-expansion.md` §K.
- Winner: ITEM-015.

**ITEM-016 — withholding diffuse via the 1.10.2 per-quad flag; relying on baked per-vertex brightness** (EU; 1.12.2→1.8.9)
- Failed because: 1.8.9 has no per-quad diffuse opt-out; `RenderItem` overwrites baked colours (double-darkening).
- Replaced by: unshaded white item quads + tint/colour path; bake alpha directly. Runtime brightness parity was left as the "only unverified-at-runtime link."
- Definitive?: Definitive for the flag absence; PARTIALLY_VERIFIED runtime.
- Evidence: `extrautilities.md` §G/§K/§M (M3i).
- Winner: ITEM-016 / RENDER-009 / ITEM-011.

**ITEM-017 — registering a single model for meta 0; assuming the `#inventory` string breaks lookup; assuming a mesh definition alone registers the variant** (EU; Thermal; OpenBlocks; RS)
- Failed because: `ItemModelMesher`'s per-meta cache pins meta 0; `#inventory` does not break lookup (disproven); mesh MRLs need `registerItemVariants`.
- Replaced by: register every metadata/variant; use `registerItemVariants`/`addVariantName`; register at end of preInit.
- Definitive?: Definitive.
- Evidence: `extrautilities.md` §K/§G; `openblocks.md` §K; `refined-storage.md` §K.
- Winner: ITEM-017 / MODEL-021/024.

**ITEM-018 — registering tint handlers via `ItemColors`/`BlockColors`; expecting world-independent colour to receive world context** (JEI; IC2; RS; Thermal)
- Failed because: no colour registries on 1.8.9; `getColorFromItemStack` has no world argument.
- Replaced by: `Item.getColorFromItemStack`/`Block.colorMultiplier`; JEI's world-independence is a declared deviation.
- Definitive?: Definitive.
- Evidence: `jei.md` §K/§F; `ic2-classic.md` §K.1; `refined-storage.md` §K.
- Winner: ITEM-018.

---

## 10. GUI / Containers (`GUI-`)

**GUI-001 — carrying both `drawDefaultBackground()` and `super.drawScreen()`** (Baubles; 1.12.2→1.8.9)
- Failed because: 1.8.9 `GuiContainer.drawScreen` already dims → double dim.
- Replaced by: drop the explicit `drawDefaultBackground()`.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`### M3b fix`.
- Winner: GUI-001 / API-005.

**GUI-002 — copying a texture without an alpha pass; a blanket "no 1.8 equivalent" note; the offhand slot-art contradiction** (Baubles; offhand; Tinkers)
- Failed because: residual RGB under transparent texels → halos; a slot-background method does have a 1.8.9 replacement (`getSlotTexture`).
- Replaced by: transparent-RGB flood-fill; override `getSlotTexture()`.
- Definitive?: Definitive (mechanism); Tinkers' fix explicitly UNVERIFIED; offhand slot-art description contradictory.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §M3b; `tinkers construct/BACKPORT_STATUS.md` §Testing Round 4; `offhand/PORTING_LOG.md` §M4.
- Winner: GUI-002.

**GUI-003 — mutating the live `GuiTeleporter` from the network handler** (Mekanism; 1.7.10→1.8.9)
- Failed because: netty-thread mutation before `initGui()` → NPE / disconnect.
- Replaced by: `Minecraft.getMinecraft().addScheduledTask(...)`.
- Definitive?: Definitive.
- Evidence: `mekanism/PORTING/PORTING_LOG.md` §`## FIX-7`.
- Winner: GUI-003 / NET-007.

**GUI-004 — folding tab content into always-on overlays; a self-contained `GuiTab` approximation (user-rejected)** (DartCraft; 1.5.2→1.8.9)
- Failed because: overlays covered tanks/inventory; the hand-rolled tab approximation did not match; CoFH/TE are not dependencies so the framework had to be copied.
- Replaced by: copy the real TE 1.8.9 CoFH tab framework into `bluedart.*`.
- Definitive?: Definitive (design); the final rewrite was only smoke/deploy-verified (user verdict PENDING).
- Evidence: `DartCraft-1.8.9/docs/PORTING_LOG.md` lines 323–344; `DEVIATIONS.md` #22; `KNOWN_ISSUES.md` C13.
- Winner: GUI-004.

**GUI-005 — sending a full value on one bar; nulling the client fluid at amount 0** (Thermal classic)
- Failed because: 16-bit truncation; `applyClientTank` nulled the fluid at amount 0 → empty bar for the first unit.
- Replaced by: lo/hi split capacity-first; `getTankLiquid()` falls back to `renderLiquid` and keeps the fluid at amount 0.
- Definitive?: Definitive.
- Evidence: `thermal expansion classic/…/PORTING_LOG.md` `S6-D3`; `## Slice 6 client fix pass 3`.
- Winner: GUI-005 / NET-005 / API-012.

**GUI-006 — using `player.getCapability(ITEM_HANDLER_CAPABILITY)`** (RS Tree B; 1.11.2→1.8.9)
- Failed because: capability registered but not attached; `insertItem` null-guards silently.
- Replaced by: `new PlayerMainInvWrapper(player.inventory)`.
- Definitive?: Definitive; retest outstanding.
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`GRID SHIFT-PULL FIX`.
- Winner: GUI-006 / ENERGY-007.

**GUI-007 — placing the offhand slot at 1.9 coordinates without moving the layout/texture** (offhand; 1.9→1.8.9)
- Failed because: "same coords, different canvas" — 1.9 moved its crafting cluster to free the offhand pocket; on 1.8.9 the slot shared an edge with the grid.
- Replaced by: port the 1.9 layout + update the GUI texture frame.
- Definitive?: Definitive (layout diff).
- Evidence: `offhand/PORTING_LOG.md` §`## M4`.
- Winner: GUI-007 / ITEM-005.

**GUI-008 — porting the 1.11 `getItemHandler()` virtual-override; assuming shift-click targets an appended slot** (RS Tree B; offhand)
- Failed because: 1.8.9 `SlotItemHandler` reads its item-handler field directly → the override is dead and the first slot touch NPEs; the generic else range decides shift-click targets.
- Replaced by: pass the live inventory to the super + override all six slot ops; keep the generic transfer for offhand.
- Definitive?: Definitive.
- Evidence: `refined storage porting project/PORTING/PORTING_STATUS.md` §`DISK MANIPULATOR FREEZE FIX`; `offhand/PORTING_LOG.md` lines 167–182.
- Winner: GUI-008.

**GUI-009 — probing neighbour chunks during `validate()` without an existence guard** (AE1 1.7.10; IC2; BuildCraft)
- Failed because: caused a `StackOverflowError` in the server tick loop when a neighbour chunk was unloaded.
- Replaced by: guard with `ChunkProvider.chunkExists` + lazy rebuild; preserve the exact BFS order.
- Definitive?: Definitive (recursion-guard pattern).
- Evidence: `ae1/port-1.7.10/PORTING/PORTING_LOG.md` `Client fix 3-3`; `ic2 classic/PORTING_STATUS.md` §Done (reactor-chamber recursion).
- Winner: GUI-009 / TE-009.

---

## 11. Worldgen Determinism (`WORLDGEN-`)

**WORLDGEN-001 — relying on map insertion order; expecting structure placement to be a pure `(seed,chunk)` function when two starts meet one box** (vanilla, `brainstorming`)
- Failed because: Java `HashMap` iteration order depends on the map's whole history; only single-start chunks are well-defined.
- Replaced by: model Java `HashMap` order (`mc-core::jhash`, including the 9th-colliding-key `treeifyBin` early resize) + single-start corpora + sort dumps by coordinate. Actual treeification is deliberately unmodelled.
- Definitive?: Definitive (Java map ordering); treeification is a documented assumption.
- Evidence: `brainstorming/handoff.md` §`## Open threads`; `_audit/brainstorming.md` §K.1.
- Winner: WORLDGEN-001.

**WORLDGEN-002 — reordering/eager/incorrect RNG draws** (vanilla, `brainstorming`)
- Attempted mistakes: unconditional `WorldGenIceSpike` edge `nextFloat()`; `WorldGenCanopyTree` leaf-layer off-by-one; `WorldGenDungeons` empty range `(3..=-1).rev()`; mineshaft chest enchant RNG order.
- Failed because: any reorder/extra draw/removed short-circuit shifts all subsequent draws on one shared LCG.
- Replaced by: reproduce draw counts and short-circuits exactly; one shared per-pass `Random`.
- Definitive?: Definitive (determinism).
- Evidence: `_audit/brainstorming.md` §G/§M; `brainstorming/handoff.md` loot/populate.
- Winner: WORLDGEN-002.

**WORLDGEN-003 — assuming one canonical biome-array index** (vanilla, `brainstorming`)
- Failed because: caves/ravines read `x + z*16` while the surface pass reads `z + x*16` (vanilla is internally inconsistent).
- Replaced by: transcribe both indexing forms.
- Definitive?: Definitive.
- Evidence: `_audit/brainstorming.md` §K.1; `brainstorming/handoff.md` §`## Done so far`.
- Winner: WORLDGEN-003.

**WORLDGEN-004 — treating cave and ravine carve passes as sharing a fill/meta rule** (vanilla, `brainstorming`)
- Failed because: cave = lava id 11 + strip floor meta; ravine = flowing_lava id 10 + keep floor meta.
- Replaced by: reproduce per-pass.
- Definitive?: Definitive.
- Evidence: `_audit/brainstorming.md` §K.1; `brainstorming/handoff.md` §`## Done so far`.
- Winner: WORLDGEN-004.

**WORLDGEN-005 — a hand-rolled "solid block" predicate instead of `getLightOpacity() != 0`** (vanilla, `brainstorming`)
- Failed because: the height map is `1 +` highest block with non-zero light opacity (water/ice count; lava/snow layers do not).
- Replaced by: the light-opacity rule + dumped `chunk::light_opacity` table.
- Definitive?: Definitive.
- Evidence: `_audit/brainstorming.md` §K.1; `brainstorming/handoff.md` Height map notes.
- Winner: WORLDGEN-005.

**WORLDGEN-006 — using the same grid seed for every structure / omitting the biome gate** (vanilla, `brainstorming`)
- Failed because: each structure has its own grid seed and biome gate.
- Replaced by: per-structure seeds (`14357617`/`10387313`/`10387312`; stronghold ring) + biome viability.
- Definitive?: Definitive.
- Evidence: `_audit/brainstorming.md` §K.1; `brainstorming/handoff.md` structure sections.
- Winner: WORLDGEN-006.

**WORLDGEN-007 — transcribing wrong block ids/metas** (vanilla, `brainstorming`)
- Attempted errors: `stone_stairs` as 109 (actually 67); silverfish `STONEBRICK` meta 0 (2); white wool 0 (15); wrong torch meta mapping; flowing vs still water; orange/blue clay meta; sandstone/metas.
- Failed because: vanilla ids/metas are not self-documenting and differ from later versions.
- Replaced by: dump tables from the live game (`BlockTableOracle`/`MaterialTableOracle`/`BiomeDecorTableOracle`); javap as truth.
- Definitive?: Definitive (class of error); the list is not exhaustive.
- Evidence: `_audit/brainstorming.md` §G/§K.1/§M/§N.
- Winner: WORLDGEN-007.

**WORLDGEN-008 — the two conflicting doc policies themselves** (vanilla, `brainstorming`) — **contradiction, unresolved**
- Attempted positions: `plan.md` §16.3 "Worldgen stays bug-for-bug" vs §1/§16.1 "without the implementation defects … Always fix."
- Failed because: the docs do not reconcile whether worldgen defects are fixable.
- Replaced by: **Not resolved.** Safe default proposed: treat seed-visible worldgen as bug-for-bug, confine fixes to a registered opt-in deviation (registry currently empty).
- Definitive?: **Unresolved contradiction** — do not present either as settled.
- Evidence: `_audit/brainstorming.md` §F.1/§P7; `brainstorming/plan.md` §1/§16.1/§16.3.
- Winner: none (policy open).

**WORLDGEN-009 — testing structure blocks against chunk-gen output; importing layout RNG into placement** (vanilla, `brainstorming`)
- Failed because: `provideChunk` only registers; `populate` writes blocks on a different RNG stream.
- Replaced by: treat layout and placement as independently testable.
- Definitive?: Definitive.
- Evidence: `_audit/brainstorming.md` §K.1; `brainstorming/handoff.md` Structure phases.
- Winner: WORLDGEN-009.

**WORLDGEN-010 — running multiple seeds per JVM** (vanilla, `brainstorming`)
- Failed because: `BiomeGenMesa` caches per-world noise on first use with the previous `field_150622_aD` (0 on a fresh JVM) → `Random(0)`.
- Replaced by: one seed per JVM (the `Random(0)` model is an assumption that holds only under that workaround).
- Definitive?: Conditional (JVM-scoped cache).
- Evidence: `brainstorming/handoff.md` Mesa cache quirk; `_audit/brainstorming.md` §O.
- Winner: WORLDGEN-010.

**WORLDGEN-011 — assuming the host `sin` is bit-identical to Java `MathHelper`** (vanilla, `brainstorming`)
- Failed because: Rust `f64::sin` mis-reduces at `PI` (1.2246064e-16 vs fdlibm 1.2246469e-16); only index 32768 differed; flipped one ore cell.
- Replaced by: pin the differing `SIN_TABLE` entry; compare the FNV-1a hash of the whole 65536-entry table.
- Definitive?: Definitive (fdlibm vs host math).
- Evidence: `brainstorming/handoff.md` `math_parity`/`SIN_TABLE`.
- Winner: WORLDGEN-011.

**WORLDGEN-012 — assuming the chunk biome array shares the surface pass's transposed indexing** (vanilla, `brainstorming`)
- Failed because: the chunk biome array is a linear `(byte) biomeID` copy at `x + z*16`.
- Replaced by: store a linear copy; compare pre-decoration `worldgen_parity`.
- Definitive?: Definitive.
- Evidence: `_audit/brainstorming.md` §K.1; `brainstorming/handoff.md` Height map/biome notes.
- Winner: WORLDGEN-012.

**WORLDGEN-013 — expecting `SHRT`; assuming village placement is order-independent** (vanilla, `brainstorming`)
- Failed because: `RightTurn` weight produces a `LeftTurn` (SHRT never produced); `HPos` is latched on first meeting → order-dependent.
- Replaced by: mirror `isSizeableStructure` + the `RightTurn`→`LeftTurn` dispatch; fixed pass order + forward==reverse guards.
- Definitive?: Definitive (vanilla quirk).
- Evidence: `_audit/brainstorming.md` §K.1; `brainstorming/handoff.md` Villages.
- Winner: WORLDGEN-013.

**WORLDGEN-014 — modelling the nether fortress pass as a fresh per-chunk `Random`** (vanilla, `brainstorming`)
- Failed because: `ChunkProviderHell.populate` reuses the shared `hellRNG`, whose state depends on chunk-load history.
- Replaced by: the canonical generate-then-populate sequence.
- Definitive?: Definitive.
- Evidence: `brainstorming/handoff.md` Nether fortresses.
- Winner: WORLDGEN-014.

**WORLDGEN-015 — reading decompiled source as the oracle** (vanilla, `brainstorming`)
- Failed because: decompiled source is not the ground-truth execution.
- Replaced by: run the real jars as the oracle (Java oracle vs Rust probe).
- Definitive?: Definitive (methodology).
- Evidence: `_audit/brainstorming.md` §J; `brainstorming/plan.md` §5.
- Winner: WORLDGEN-015.

**WORLDGEN-016 — silently dropping differing chunks from the corpus** (vanilla, `brainstorming`)
- Failed because: it hides divergences; the project instead lists excluded chunks explicitly.
- Replaced by: keep the exact chunks and list excluded chunks; close gaps by porting the block-update subsystem.
- Definitive?: Definitive (methodology); the 1-block ore-edge diff cause remains **open**.
- Evidence: `brainstorming/handoff.md` Open threads/populate stages; `_audit/brainstorming.md` §F.2.
- Winner: WORLDGEN-016.

**WORLDGEN-017 — `BlockBush.canPlaceBlockAt` calling `super`; retrogen `saveData/loadData` with no `@SubscribeEvent`** (Extra Utilities; 1.7.10→1.8.9)
- Failed because: `super` still hits `BlockBush`; the source retrogen handler registered on a bus but nothing fired.
- Replaced by: test replaceability directly; exclude the dead retrogen with evidence.
- Definitive?: Definitive.
- Evidence: `extrautilities-1.8.9/PORTING_LOG.md` M10b.
- Winner: WORLDGEN-017.

**WORLDGEN-018 — worldgen that triggers chunk generation while generating a chunk (cascading/recursive)** (ActuallyAdditions; 1.11.2→1.8.9)
- Failed because: cascading generation changes RNG ordering and can recurse; upstream fixed it.
- Replaced by: port the fixed r110 behaviour. (No AA worldgen was ported at the audited state — verification gap.)
- Definitive?: Definitive (upstream fix); unverified in-port.
- Evidence: `ActuallyAdditions-1.11.2/update/changelog.md`; `actually additions/PORTING/PORT_PLAN.md` M7.
- Winner: WORLDGEN-018 (not started).

**WORLDGEN-019 — keeping numeric biome ids** (BuildCraft; 1.5.2→1.8.9)
- Failed because: 1.8.9 uses a biome registry; source defaults 160/161 collide.
- Replaced by: register biomes by name; relocate defaults 160/161 → 126/127 with config write-back.
- Definitive?: Definitive.
- Evidence: `BuildCraft porting/…/API_DELTA.md` item 8; `FEATURE_LEDGER.md` §Slice 3.
- Winner: WORLDGEN-019.

**WORLDGEN-020 — using the host `log`/`atan2`/`cos`/`sin` and assuming bit-equality** (vanilla, `brainstorming`)
- Failed because: Java `MathHelper`/`StrictMath` use fdlibm, which can differ by 1 ULP.
- Replaced by: defer `nextGaussian`/`MathHelper.atan2`; pin differing entries; stronghold uses Rust `f64::cos/sin` (exactness stated as an assumption).
- Definitive?: Definitive (fdlibm dependency); `f64::cos/sin` exactness for the corpus is an unverified assumption.
- Evidence: `brainstorming/handoff.md` Open threads/Strongholds; `_audit/brainstorming.md` §O.
- Winner: WORLDGEN-020.

---

## 12. Vanilla / Forge API Traps (`API-`)

**API-001 — `required-after:forge` lowercase** (Baubles; 1.12.2→1.8.9)
- Failed because: the 1.8.9 Forge mod id is capital-`Forge`; lookup is case-sensitive → "requires mods [forge]".
- Replaced by: `required-after:Forge@[11.15.1.2318,);`.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`### M2 fix 1`.
- Winner: API-001.

**API-002 — `stack.isEmpty()`/`ItemStack.EMPTY`/`NonNullList`; treating a zero-size stack as real; a scripted blanket rename** (Baubles; AA; IC2; RS)
- Failed because: absent on 1.8.9; empty = `null`; the RS allowlist script misfired on qualified calls.
- Replaced by: null checks (`stack == null || stack.stackSize <= 0`); store/return `null`.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`### M1b`; `actually additions/PORTING/API_DELTA.md` §`## 2`.
- Winner: API-002 / ITEM-013.

**API-003 — waiting for `ModelRegistryEvent`; binding models in `init`** (Baubles; Friendly Chests; Thermal)
- Failed because: absent on 1.8.9; the bake consumes registrations between preInit and init.
- Replaced by: `ModelLoader.setCustomModelResourceLocation` at the end of preInit.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`## M3a`; `archive/thermal series/SESSION_HANDOFF.md` §6.
- Winner: API-003 / MODEL-020.

**API-004 — lowercase `en_us.lang`** (Baubles; AA)
- Failed because: 1.8.9 keys lang data by the exact case-sensitive uppercase locale filename; lookup uses `en_US`.
- Replaced by: uppercase region filenames.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`## M3a fix`.
- Winner: API-004 / MODEL-017.

**API-005 — keeping the explicit `drawDefaultBackground()` alongside `super.drawScreen()`** (Baubles; 1.12.2→1.8.9)
- Failed because: 1.8.9 `GuiContainer.drawScreen` already dims.
- Replaced by: drop the explicit call.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`### M3b fix`.
- Winner: API-005 / GUI-001.

**API-006 — rewriting/removing the `displayGuiScreen(null)` substitution via ASM; a first fix that kept the selection screen** (1.8.9fix)
- Failed because: the substitution guarantees something renders with no world (removing it risks black screens); the first iteration left the world-creation screen flashing instead.
- Replaced by: intercept with Forge events (`GuiOpenEvent`) + a neutral `JoinHoldScreen`; no ASM.
- Definitive?: Definitive (vanilla behaviour); this record has runtime/user evidence.
- Evidence: `1.8.9fix/docs/INVESTIGATION.md` §1/§6/§7/§9.
- Winner: API-006.

**API-007 — cancelling `GuiScreenEvent.PotionShiftEvent`; JEI dropping the suppression** (1.8.9fix; JEI)
- Failed because: `PotionShiftEvent` does not exist on 1.8.9.
- Replaced by: WORKAROUND — `InitGuiEvent.Post` + `ClientTickEvent END` + `ObfuscationReflectionHelper`; JEI instead declared a deviation and dropped it.
- Definitive?: Definitive (event absent); the workaround is **UNVERIFIED** (testing matrix blank).
- Evidence: `1.8.9fix/docs/ARCHITECTURE.md` §`Runtime behavior`; `1.8.9fix/docs/TESTING.md`; `JEI/PORTING/PORTING_LOG.md` S3.
- Winner: API-007 (unverified).

**API-008 — returning `getDrops` (full-meta damage) from `getPickBlock`** (EU; 1.7.10→1.8.9)
- Failed because: `ForgeHooks.onPickBlock` matches the hotbar by strict `isItemEqual` (item + damage) + tags; only facing-0 ever matched.
- Replaced by: `getPickBlock` returns a canonical `ItemStack(item,1,0)` (+ ench NBT); drops keep full-meta damage.
- Definitive?: Definitive.
- Evidence: `extrautilities-1.8.9/PORTING_LOG.md` §`## Milestone 3k`.
- Winner: API-008.

**API-009 — assigning `getRegistryName()` directly to a `ResourceLocation`** (IC2; JEI; 1.10.2→1.8.9)
- Failed because: 1.8.9 `getRegistryName()` returns a `String`.
- Replaced by: `new ResourceLocation(getRegistryName())`.
- Definitive?: Definitive.
- Evidence: `porting ic2c…/API_DELTA.md` §`### 1.31`; `JEI/PORTING/PORTING_LOG.md` S6.
- Winner: API-009 / REG-016.

**API-010 — calling newer event getters** (Baubles; BuildCraft; IC2; JEI; Friendly Chests)
- Failed because: 1.8.9 event classes expose public fields, not getters.
- Replaced by: read the public field directly.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`### Events`; `porting ic2c…/API_DELTA.md` §`### 1.16`; `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §`## Session 3`.
- Winner: API-010.

**API-011 — direct `stackTagCompound` access** (Thermal/CoFH; 1.5.2→1.8.9)
- Failed because: the field is private on 1.8.9.
- Replaced by: `hasTagCompound()`/`getTagCompound()`/`setTagCompound()`/`setTagInfo()`.
- Definitive?: Definitive.
- Evidence: `thermal expansion classic/…/API_DELTA.md` §`## General (all slices)`.
- Winner: API-011 / ITEM-013.

**API-012 — sending a full 32-bit value through one progress bar** (Thermal; IC2; 1.5.2/1.10.2→1.8.9)
- Failed because: `sendProgressBarUpdate` carries a short (16-bit).
- Replaced by: split into 16-bit halves, capacity first; reassemble client-side.
- Definitive?: Definitive.
- Evidence: `archive/thermal series/ARCHITECTURE.md` §`### 13.3`; `porting ic2c…/API_DELTA.md` §`### 1.20`.
- Winner: API-012 / NET-005 / GUI-005.

**API-013 — using `getWorldTime()` where total time was meant** (BuildCraft; Thermal; 1.5.2→1.8.9)
- Failed because: `getWorldTime()` is time-of-day (frozen/wrapping).
- Replaced by: `getTotalWorldTime()`.
- Definitive?: Definitive.
- Evidence: `BuildCraft porting/…/API_DELTA.md` §`## Slice 7 behavioral notes` items 18/30.
- Winner: API-013 / TE-007.

**API-014 — calling newer getters/arities (`getGuiLeft()`, 4-arg `drawButton`, treating `onPickupFromSlot` as returning `ItemStack`)** (Baubles; IC2)
- Failed because: 1.8.9 GUI/slot API is smaller/different.
- Replaced by: protected fields via `ReflectionHelper`; drop the redundant `renderHoveredToolTip()`; 3-arg `drawButton`; `onPickupFromSlot`/`onTake` are void.
- Definitive?: Definitive.
- Evidence: `baubles/Baubles 1.8.9/PORTING_LOG.md` §`### GUI`; `porting ic2c…/API_DELTA.md` §`### 1.14`/`### 1.30`.
- Winner: API-014.

**API-015 — `getSide()` for side-gated logic; a constant `true` in `PlatformClient`** (AE1; IC2; 1.5.2/1.10.2→1.8.9)
- Failed because: `getSide()` is the physical side; in single-player server logic saw CLIENT (grid stayed 0; machines faced DOWN; GUIs never opened).
- Replaced by: thread-based `getEffectiveSide()` / `!isSimulating()`.
- Definitive?: Definitive.
- Evidence: `ae1/AE-1.8.9/PORTING/STATE.md` §`## Root-cause fix 3b-4`; `porting ic2c…/API_DELTA.md` §`### 1.11`.
- Winner: API-015 / TE-008.

**API-016 — importing/using 1.9+ init/constant classes** (IC2; AA; Baubles; 1.10.2/1.11.2/1.12.2→1.8.9)
- Failed because: `TextFormatting`/`ITextComponent`/`MobEffects`/`Enchantments`/`SoundEvents`/`I18n` were reorganised after 1.8.9.
- Replaced by: `IChatComponent`/`ChatComponentText`/`EnumChatFormatting`, `Potion.digSpeed.id`, `Enchantment.*`, string sound names, `StatCollector`; `MobEffects.NAUSEA` → `Potion.confusion` (declared deviation).
- Definitive?: Definitive.
- Evidence: `porting ic2c…/API_DELTA.md` §`### 1.4`/`### 1.12`/`### 1.22`; `actually additions/PORTING/API_DELTA.md` §`## 1`/`## 10`/`## 12`.
- Winner: API-016.

---

## 13. Summary of definitive in-game rejections

| Record | Approach | Outcome | Definitive? |
|---|---|---|---|
| `RENDER-020` | IC2 baked-cable prototype (`e317d7d`) | Reverted (`c5bc977`); TESR kept; later `ISmartBlockModel` attempt accepted | No — root cause not established; "not a proof baked cables cannot work" |
| `MODEL-024` | "`#inventory` breaks file lookup" theory | Explicitly marked WRONG | Yes for the theory; first-probe cause open |
| `ENERGY-009` | Private `buildcraft.api.power` namespace to avoid a "collision" | Reversed (`S2-D7`); collision fear unfounded | Yes (design correction) |
| `ENERGY-005` | `getField()` reflection fallback | Silently failed on protected fields | Yes (Java reflection) |
| `RENDER-007` | OpenBlocks Fan baked model + GL-yaw | Detached blades / fixed facing; root cause never isolated | No (mechanism unknown) |
| `RENDER-018` | OpenBlocks 1.12.2 `thirdperson_righthand` numbers | User-REJECTED (tiny/flat/floating) | Yes (frame-shift) |
| `GUI-004` | DartCraft hand-rolled `GuiTab` approximation | User-rejected; TE framework copied | Yes (design) |
| `RENDER-014` / `ITEM-014` | Third-person roll 0 for the drum | Superseded by 170; intra-doc contradiction | Conditional (empirical) |

---

## Investigation Needed

Prioritised (highest first). Each maps to an unresolved item in `06_UNRESOLVED_QUESTIONS.md`.

1. **`RENDER-020` — why did the first baked-cable prototype "break things in-game"?** Root cause not documented; the record explicitly forbids treating the first failure as proof. Re-read `ic2 classic/M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase I and the reverted commit pair (`e317d7d` → `c5bc977`); compare against the later accepted `ISmartBlockModel` migration to identify what changed.
2. **`MODEL-024` — cause of the first-probe OpenBlocks item-file-lookup failure.** The `#inventory` theory is disproven, but the underlying failure remains unexplained. Re-run the probe / read the OpenBlocks `PORTING_LOG.md` fix-loop entries in order.
3. **`REG-012`/`ITEM-009`/`TE-016` — the nested `AttachCapabilitiesEvent.Item` asymmetry.** "Provably never fires" (ARCHITECTURE) vs "unresolved" (PORTING_LOG). Decompile the event dispatcher / inspect `EventSubscriptionTransformer` to establish the mechanism; do not resolve the contradiction without evidence.
4. **`TE-B` fix contradiction (`ENERGY-003`/`ENERGY-005`/`ENERGY-010`).** `FIX_SUMMARY.md` (reflection) vs `PORTING_STATUS.md` §6 (`EnergyStorageAdv` subclass). Read both original docs and the final `TileMachineBase.java`; the two fixes are mutually exclusive.
5. **Toolchain determinism (`BUILD-002`/`BUILD-004`).** When does `:reobfJar` in `build` no-op? Reproduce across an IC2-style and an extrautilities-style tree; capture the Gradle task graph and `rangemap` state.
6. **`MODEL-024`/`ITEM-017` — `#inventory` stripping vs `accepts()` prefix.** Confirm Forge's `ModelBakery.java.patch` `#`-stripping and the `ForgeBlockStateV1.getBlockLocation` prefix against the 2318 source.
7. **`RENDER-006` — does `GlStateManager` actually coalesce/cache GL state observably?** The audit found only an assumption (`BuildCraft ASSUMPTIONS.md` A30). Read the 1.8.9 `GlStateManager` source.
8. **Cross-mod failure-class recurrence** (toolchain/no-op reobf, `builtin/generated`, `block/block`, `register(Class)`, RF clash, side-stripping) — confirm each is truly the same root cause and not coincidental before any framework-level consolidation. This must not be assumed (see `_HARVEST` "no cross-mod transfer" rule).
9. **`TE-011` — why does the OpenBlocks break path observe no TE inside `getDrops`?** "Cause unknown statically"; the stash workaround is robust but the root cause is open.
10. **`MIXIN-005`/`MIXIN-006` — undocumented Mixin mechanisms** (extends-own-target crash; package ownership). Decompile/inspect MixinBooter 11.17 internals.
