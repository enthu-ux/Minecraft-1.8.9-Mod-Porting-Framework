# 10 — PILOT TEST REPORT — Refined Storage
### Framework validation against an existing port (documentation-only; no source code touched)

- **Subject:** Refined Storage. **There are two independent ports** — Tree A (`mods/refined-storage/`, 0.7.19 / MC 1.9.4 → 1.8.9) and Tree B (`mods/refined-storage-porting-project/`, 1.4.21 / MC 1.11.2 → 1.8.9). The A-vs-B authority question is `UNRESOLVED` (`staging/07_DOCUMENTATION_CONFLICTS.md`; `staging/06` C13). Both are reviewed separately; **their status is never merged.**
- **Method:** navigate from `SKILL.md` → `docs/core/*` → the mod's seven files → `docs/reference/*`/`docs/subsystems/*` → `staging/extractions/` by record ID. No mod source was read or changed.
- **Evidence base:** the 14 mod files above, the audit `staging/_audit/refined-storage.md`, and extraction records cited inline.

---

## Part 1 — Structured review

### 1. Original mod architecture

**Tree A (0.7.19 / MC 1.9.4).** Entry `RefinedStorage` (`@Mod`) → `CommonProxy`/`ClientProxy`/`ServerProxy`; `RefinedStorageBlocks` (20 blocks) and `RefinedStorageItems` (10 items); 18 tile entities; `SimpleNetworkWrapper` messages; `GuiHandler` + `RefinedStorageGui` IDs 0–16 (17 GUI IDs); integrations JEI and Storage Drawers; MFR `DeepStorageUnit` excluded. Controller-centric network (controller/grid/relay + storage backends + wired slaves). Adaptation rule: "preserve all of the above; smallest mechanical change only." (`mods/refined-storage/SOURCE_ARCHITECTURE.md`; audit §C/§I.)

**Tree B (1.4.21 / MC 1.11.2).** Source inventory "497 .java / 840 files; 33 block classes + 30 item classes; 27 containers + 25 GUIs + 30 packets"; capability-centric storage network; nine enumerated `ARCHITECTURE.md` adaptations (registration, BlockState, energy, fluids, sync, containers, items/text/rendering). Rendering initially pass-through shells, restored in Slice 5 via TRSR/smart models + TESR fullbright. (`mods/refined-storage-porting-project/SOURCE_ARCHITECTURE.md`; audit §I.)

### 2. Implemented subsystems

- **Tree A:** foundation (`BlockBase`/`ItemBase`/`TileBase`), network `api/*` (17 files), RF energy bridge, controller core, cable + crafter/transmitter, grid behaviour + messages + GUIs, 11 machines + items + solderer + 13 GUIs, JEI support, `ProcessingPatternEncoder`, Storage Drawers compat, 1.2.x monitor rework + crafting preview.
- **Tree B:** scaffold/foundation, blocks/items/assets, tiles/sync, containers/GUIs/recipes/storage, energy (`EnergyStorageAdv` + RF bridge), fluids (classic `IFluidHandler`), JEI plugin (9 files), Slice-5 rendering (in progress).

### 3. Porting milestones

| Tree | Model | Documented completion |
|---|---|---|
| A | M00–M10 checklist (retrospective) | all `[x]`; but M01/M02/M05/M08 = `USER_ATTESTED`; M03/M04/M06/M07/M09/M10 = build GREEN/deployed, **gameplay `UNVERIFIED`** |
| B | Phase 0–6 as Slices 1–6 | Phase 0–3 done; Slices 1/2/3+4a+4b `USER_ATTESTED`; JEI `BUILD_VERIFIED`; **Slice 5 in progress (statically verified only)**; Slice 6 / Phase 5 / Phase 6 / `FINAL_REPORT` **not started** |

(`mods/refined-storage/PORTING_PLAN.md`; `mods/refined-storage-porting-project/PORTING_PLAN.md`.)

### 4. Important source→target differences

| Difference | Tree | Framework home |
|---|---|---|
| `builtin/generated` has no implicit hand transforms → explicit `display` | A | `docs/reference/MINECRAFT_1.8.9.md` §4; `docs/subsystems/MODELS_AND_TEXTURES.md` |
| `registerBlock`/`registerItem` + mod-id prefixing (no `setRegistryName`-style API in the source) | A, B | `docs/reference/FORGE_1.8.9.md` §2 |
| No Forge Energy → mod-local + RF 1.8 bridge | A, B | `docs/subsystems/ENERGY_AND_CAPABILITIES.md` |
| No fluid capabilities → classic `IFluidHandler` | B | `docs/subsystems/TILE_ENTITIES_AND_DATA.md` (cross-ref) |
| `DataSerializer(s)` gone → mod-local `TileData` wire encoding | B | `docs/subsystems/NETWORKING.md` |
| Chunk packets carry only `writeToNBT`; no update-tag; S35 does not re-render | B | `docs/reference/MINECRAFT_1.8.9.md` §6; `docs/subsystems/TILE_ENTITIES_AND_DATA.md` §2.4 |
| `CapabilityItemHandler` registers but never attaches to players | B | `docs/subsystems/GUI_AND_CONTAINERS.md` §2.4 |
| `SlotItemHandler` reads its field directly (override `getItemHandler()` is dead) | B | `docs/subsystems/GUI_AND_CONTAINERS.md` §2.3 |
| `IModel.bake` returns `IFlexibleBakedModel` | B | `docs/reference/MINECRAFT_1.8.9.md` §2 (`MODEL-023`) |
| `ModelBakery.registerItemVariants` required; custom `StateMap` suppresses `inventory` variant | B | `docs/subsystems/MODELS_AND_TEXTURES.md` §2.3 |
| `ItemStack.isEmpty()`/`EMPTY` absent → null semantics | B | `docs/reference/MINECRAFT_1.8.9.md` §1 |

### 5. Previously solved technical problems

Tree B (richer): RF classpath skew (`EnergyStorageAdv` decoupling); RF hierarchy inversion (declare all three interfaces); disk-state persistence in `write()`/`read()`; drive re-render via `markBlockRangeForRenderUpdate`; grid shift-pull via `PlayerMainInvWrapper`; disk-manipulator freeze via overriding all six slot ops; external-storage null-slot NPE; TRSR orientation bug; `_smart` blockstate split; `IModel.bake` return type. Tree A: flat-item `display` fix; missing `registerBlock(CABLE)` NPE; GUI texture misplacement. (`mods/*/KNOWN_ISSUES.md`, `IMPLEMENTATION_NOTES.md`.)

### 6. Known mistakes and rejected approaches

- **Tree A:** none recorded as failed fixes; the initial DROP→restore reversals for JEI/Storage Drawers/MFR are decisions, not failures.
- **Tree B:** E/W swap reverted ("not fixed at all"); custom-loader first attempt `StackOverflowError`; `IModel.bake` returning `IBakedModel`; TEMP RS-DIAG logging shipped/removed repeatedly; single byte-scan false-clean. (`mods/refined-storage-porting-project/KNOWN_ISSUES.md`.)
- Framework-level: `docs/REJECTED_APPROACHES.md` lists the reobf, RF, TE-sync, and model rejections that apply here.

### 7. Relevant reusable patterns (and their homes)

| Pattern | Home |
|---|---|
| Decouple storage from a version-unstable API base; declare the full interface set | `docs/subsystems/ENERGY_AND_CAPABILITIES.md` §2.3 (cross-ref `docs/core/PORTING_PRINCIPLES.md` R-I2) |
| Persist client-visible state in the NBT the target syncs; force re-render on S35 | `docs/subsystems/TILE_ENTITIES_AND_DATA.md` §2.4, `NETWORKING.md` §2.3 |
| Wrap the player inventory (`PlayerMainInvWrapper`) for 1.8.9 shift-pull | `docs/subsystems/GUI_AND_CONTAINERS.md` §2.4 |
| Override all six slot ops; `getItemHandler()` is dead on 1.8.9 | `docs/subsystems/GUI_AND_CONTAINERS.md` §2.3 |
| Explicit item `display` transforms | `docs/subsystems/MODELS_AND_TEXTURES.md` §2.1 |
| Reobf iron gate | `docs/core/VALIDATION_AND_TESTING.md` §3 |
| `_smart` blockstate split / register every mesh MRL | `docs/subsystems/MODELS_AND_TEXTURES.md` §2.3 |

### 8. Testing procedures

- **Tree A:** per-milestone `gradlew build --offline` + reobf `javap` + jar SHA-256 + Prism hash match (`BUILD_VERIFIED`); M01/M02/M05/M08 user-tested (`USER_ATTESTED`); **no test matrix; no dedicated-server smoke.**
- **Tree B:** `evidence/build-proof.log` (BUILD SUCCESSFUL); per-slice builds with the reobf iron gate; `evidence/server-boot.txt` (`SERVER_VERIFIED`); `evidence/client-load.txt` (`USER_ATTESTED`); `TEST_MATRIX.md` maps rows to verification/side; Phase-5 gates not started.
- Ceiling is `USER_ATTESTED`; no agent-run client test exists (`docs/core/VALIDATION_AND_TESTING.md` §5.4).

### 9. Remaining issues

- **Tree A:** six milestones lack gameplay verification; no test matrix/dedicated-server smoke; packet count 17 vs 19; Storage Drawers dropped-vs-restored; `ARCHITECTURE.md` stale.
- **Tree B:** Slice 5 (rendering) in progress and only statically verified; drive-disk render unconfirmed; Slice 6/Phase 5/Phase 6/`FINAL_REPORT` not started; seven upstream open blocking questions never struck; capability-availability risk never closed with a test; permission basis open; source version 1.4.21 uncorroborated (changelog tops at 1.4.20).

---

## Part 2 — Knowledge retrieval challenge

For each solution: original documentation → root cause → solution → applicability → verification → limitations. (All retrieved via the framework; none rediscovered from scratch.)

### S1 — RF classpath skew breaks `EnergyStorage.setCapacity(int)`
- **Original documentation:** `mods/refined-storage-porting-project/KNOWN_ISSUES.md` ("Known root causes", RF skew), `.../IMPLEMENTATION_NOTES.md` ("Port-specific workarounds"), `.../DECISIONS.md` #2–#3; records `ENERGY-003`, `ENERGY-004`, `ENERGY-010`; home: `docs/subsystems/ENERGY_AND_CAPABILITIES.md` §2.3 (and §4).
- **Root cause:** on 1.8.9 all mods share one classloader; Actually Additions ships a newer RF copy that wins the classpath and removed `setCapacity(int)`, so a call on the inherited cofh `EnergyStorage` throws `NoSuchMethodError`. Separately the winning copy inverts the interface hierarchy so `instanceof IEnergyReceiver` is false.
- **Solution:** `EnergyStorageAdv` with its own fields (same CoFH math, zero cofh references) + declare `IEnergyHandler`, `IEnergyReceiver`, `IEnergyProvider` on `TileController`/`TilePortableGrid`.
- **Applicability:** the decoupling principle is universal where a required API base is version-unstable (`docs/core/PORTING_PRINCIPLES.md` R-I2); the exact fix is RS-specific.
- **Verification:** BUILD_VERIFIED + hash-verified deploy (RS-B `STATUS.md`); interop retest **pending**. `PARTIALLY_VERIFIED`.
- **Limitations:** the classpath-order claim ("alphabetically") needs a classpath dump (`UQ-ENERGY-3`); the Thermal analogue is self-contradictory (`ENERGY-005` reflection vs `ENERGY-010`), so the recommendation rests on RS/AA evidence (`docs/subsystems/ENERGY_AND_CAPABILITIES.md` §5).

### S2 — Disk state not carried to the client
- **Original documentation:** RS-B `KNOWN_ISSUES.md` ("Disk-NBT sync"), `IMPLEMENTATION_NOTES.md`; records `TE-005`, `NET-009`; home: `docs/subsystems/TILE_ENTITIES_AND_DATA.md` §2.4.
- **Root cause:** 1.8.9 chunk packets carry only `writeToNBT` and there is no `getUpdateTag`/`handleUpdateTag`; the source's 1.11 `getUpdateTag` path does not exist, so derived disk state never reaches the client.
- **Solution:** persist freshly-computed disk state in `writeToNBT`/`readFromNBT`, `hasKey`-guarded so pre-fix saves read a safe default.
- **Applicability:** universal (persist client-visible state in the synced NBT) — `docs/reference/MINECRAFT_1.8.9.md` §6.
- **Verification:** hash-verified redeploy; `PARTIALLY_VERIFIED`.
- **Limitations:** resolved keys only on chunks saved post-fix; drive disks still `UNVERIFIED` (`UQ-BUILD-12`).

### S3 — S35 applies tile data but does not re-render
- **Original documentation:** RS-B `KNOWN_ISSUES.md` ("Drive render"); record `NET-009`; home: `docs/subsystems/TILE_ENTITIES_AND_DATA.md` §2.4 / `NETWORKING.md` §2.3.
- **Root cause:** the 1.8.9 `S35` handler applies the payload but never marks the block for render update.
- **Solution:** call `markBlockRangeForRenderUpdate` from `onDataPacket`.
- **Applicability:** universal for live client-visible TE changes.
- **Verification:** deployed/hash-verified; drive-disk visual still `UNVERIFIED`; `PARTIALLY_VERIFIED`.
- **Limitations:** S2 and S3 are **distinct** fixes that are often described together; retrieve both, not one.

### S4 — Grid shift-pull fails
- **Original documentation:** RS-B `KNOWN_ISSUES.md` ("Grid shift-pull"), `IMPLEMENTATION_NOTES.md`; records `GUI-006`, `ENERGY-007`; home: `docs/subsystems/GUI_AND_CONTAINERS.md` §2.4.
- **Root cause:** 1.8.9 Forge **registers** `ITEM_HANDLER_CAPABILITY` but never **attaches** it to players, so `player.getCapability(...)` is null.
- **Solution:** `new PlayerMainInvWrapper(player.inventory)`.
- **Applicability:** universal 1.8.9 capability fact (`docs/reference/FORGE_1.8.9.md` §6).
- **Verification:** hash-verified redeploy; user retest documented for slices 3+4 (contested by `STATE.md` "user test pending"); slices 3+4 committed and "user-verified in Prism" per `PORTING_STATUS.md` (`74194a5`).
- **Limitations:** resource location/retest conflict; treat as `PARTIALLY_VERIFIED`/`USER_ATTESTED`.

### S5 — Disk-manipulator slot freeze
- **Original documentation:** RS-B `KNOWN_ISSUES.md` ("Disk manipulator freeze"); record `GUI-008`; home: `docs/subsystems/GUI_AND_CONTAINERS.md` §2.3.
- **Root cause:** `SlotItemHandler.getItemHandler()` is virtual on 1.11 but a dead override on 1.8.9, and the port passed `null` to the super; first slot touch NPEs.
- **Solution:** pass the live inventory and override all six slot ops (`getStack`/`putStack`/`isItemValid`/`decrStackSize`/`getItemStackLimit`/…).
- **Applicability:** universal 1.8.9 GUI pattern.
- **Verification:** fix recorded; slices 3+4 user-verified (contested); `PARTIALLY_VERIFIED`.
- **Limitations:** the "override `getItemHandler()`" idiom is a trap ported from 1.11.

### S6 — Flat items render oversized/flat
- **Original documentation:** `mods/refined-storage/IMPLEMENTATION_NOTES.md`/`KNOWN_ISSUES.md` (M01 fix), Tree A `DECISIONS.md` #8; record `MODEL-018`; home: `docs/reference/MINECRAFT_1.8.9.md` §4 / `docs/subsystems/MODELS_AND_TEXTURES.md` §2.1.
- **Root cause:** 1.8.9 `builtin/generated` lacks 1.9's implicit hand transforms, so no `display` = identity transform.
- **Solution:** add the vanilla flat-item `display` block to `silicon.json` and `quartz_enriched_iron.json`.
- **Applicability:** universal mechanism; the numbers are version-specific.
- **Verification:** `USER_ATTESTED` (M01 "user-tested PASS"); documented in `RENDERING.md`.
- **Limitations:** apply to every flat item, not just those two (the framework rule generalises the M01 instance).

### S7 — Startup NPE at `ModelLoader.setCustomModelResourceLocation`
- **Original documentation:** Tree A `KNOWN_ISSUES.md` ("M04 crash"); audit §K.13; home: `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md`.
- **Root cause:** the 1.8.9 `BuiltInModelLoader`/`GameData` block→item map is populated only by block registration; `RefinedStorageBlocks.CABLE` was never registered, so the lookup NPE'd at `ModelLoader.java:1078`.
- **Solution:** `registerBlock(RefinedStorageBlocks.CABLE)` in preInit.
- **Applicability:** universal 1.8.9 registration rule.
- **Verification:** fixed + deployed; gameplay `UNVERIFIED` (M04). `BUILD_VERIFIED`/`PARTIAL`.
- **Limitations:** none beyond the general registration timing.

### S8 — Reobfuscation shipped unmapped jars
- **Original documentation:** RS-B `DECISIONS.md` #7, `TESTING.md`, `KNOWN_ISSUES.md` (false-clean); records `BUILD-002..007/016`; home: `docs/core/VALIDATION_AND_TESTING.md` §3, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md` §4.
- **Root cause:** FG 2.1 `:reobfJar` can silently no-op inside `gradlew build`, and `runServer`/`runClient` rewrite `build/libs` unmapped → production `NoSuchMethodError`; a single byte-scan or empty `javap` falsely scores 0.
- **Solution:** the reobf iron gate — clean, full build, explicit `gradlew reobfJar`, boot test, explicit reobf again, byte-scan twice, deploy with no Gradle task between.
- **Applicability:** universal ForgeGradle 2.1 (`docs/core/PORTING_PRINCIPLES.md` R-E1).
- **Verification:** `RUNTIME_VERIFIED` for the failure; `BUILD_VERIFIED` for the remedy.
- **Limitations:** the exact `:reobfJar` no-op mechanism is `UNRESOLVED` (`docs/core/TARGET_ENVIRONMENT.md` §8).

---

## Part 3 — Framework test findings

### 3.1 Knowledge successfully retrieved
- All eight solutions above were located **from the documentation alone** (mod files → subsystem/reference → record ID) with no source reading and no rediscovery.
- The one-home rule worked: the RU skew, TE sync, GUI capability, model-display, registration, reobf, and RF facts each had a clear subsystem/reference home plus record IDs.
- The reobf gate, absent-API list, and `display` transforms were retrievable directly at the framework level.

### 3.2 Knowledge difficult to locate
- **Multi-record patterns:** S1 required assembling `ENERGY-003` + `ENERGY-004` + `ENERGY-010` across `KNOWN_ISSUES.md` + `DECISIONS.md` + the subsystem. A symptom→records index would shorten this.
- **Closely-related fixes confused:** S2 (persistence) and S3 (re-render) are almost always described together; separating them required close reading.
- **`_smart` split / custom loader:** only in `IMPLEMENTATION_NOTES.md`, and `MODEL-024` is labelled `PARTIALLY_VERIFIED / REJECTED for the #inventory theory` — the record conflates the rejected theory with the working `_smart` fix.
- **Original raw docs:** the route to the *original* source documents (`refined storage porting project\PORTING\…`, `refined storage\refined storage 1.8.9\…`) is only via the "Evidence summary" lines; the framework does not carry a per-mod "source-doc index".

### 3.3 Missing documentation
- **Tree A:** no test matrix, no dedicated-server smoke, no dedicated "Known bugs" section, no stated current release hash.
- **Tree B:** drive-disk final result; permission basis; corroboration of source 1.4.21; closure of the capability-availability risk; current deployed-jar identity.
- **Cross-cutting:** no per-mod **solutions index**; no framework-level **symptom→record** lookup (retrieval relies on `grep staging/extractions/`).

### 3.4 Contradictions (all inherited, unresolved)
- Packet/message count **17 vs 19** (Tree A).
- Storage Drawers **DROPPED vs restored/deployed** (Tree A).
- "Port complete" vs "gameplay test pending" (Tree A).
- Tree B: **Slice 5 committed vs uncommitted tree**; **"Not started: Slice 5" vs "Slice 5 IN PROGRESS"**; multiple superseding deployed-jar SHA-256s; **JEI DROP-all vs RESTORED**; plan approval pending vs approved; energy decision TBD vs decided; capabilities risk closed vs open; slices 3+4 "user test pending" vs "USER-VERIFIED … COMMITTED".
- **A vs B authority** — unresolved by policy.
(All are recorded in `staging/07_DOCUMENTATION_CONFLICTS.md`; the pilot did not resolve them.)

### 3.5 Incorrect / risky assumptions carried from the source docs
- Tree A calls the RF classpath-collision concern "unfounded", while Tree B proved a real break (`ENERGY-003`). The framework correctly flags this as a cross-record conflict, but the mod docs state it in opposite directions.
- "Port complete" (Tree A) is asserted despite pending gameplay verifications.
- "user-verified" labels where the sibling file says "pending".
- Framework-level (not RS-specific): the `sendProgressBarUpdate` "16-bit truncation" claim flagged in `staging/09_FRAMEWORK_AUDIT.md` H-04 — relevant if RS GUI sync relied on it.

### 3.6 Skill weaknesses observed
- **No competing-port step.** `SKILL.md` says "Before modifying an existing port, read its individual mod documentation", but Refined Storage has two directories; the skill does not tell the agent to check for competing ports first. (This is the framework audit's M-07 area.)
- **No retrieval index.** Phase 1 says "Search … `staging/extractions/` (grep)", which is the right mechanism but not a targeted path; a symptom→record map would help.
- **Mod doc links to subsystem sections are sometimes file-level**, not §-level, so locating the exact recipe meant opening the file.
- **New-mod bootstrap** (from `staging/09` M-07) was not exercised because Refined Storage already has docs, but it remains a gap.
- **Source-doc path ambiguity** (from `staging/09` H-05) was not hit here because the RS mod docs mostly qualify or summarise source paths, but it is a latent risk.

### 3.7 Suggested improvements
1. **Per-mod `SOLUTIONS.md` index** listing solved problems → record ID(s) → subsystem §home → verification label. (Directly targets §3.2.)
2. **Framework-level symptom index** (`docs/` or `staging/`) mapping common symptoms (crash, missingno, NPE, NoSuchMethodError) → records/subysstem docs.
3. **Split conflated records:** keep `MODEL-024`'s disproven `#inventory` theory separate from the `_smart` split; split `NET-009` into persistence vs re-render if practical.
4. **Competing-ports note in `SKILL.md`** and `mods/README.md`: when a mod has two directories, read `staging/07` Part 2 before proceeding.
5. **Mark unverified/contested inline** at the point of use (e.g. the 16-bit claim; the Thermal RF fix) so a reader does not treat them as settled.
6. **Add a "source-doc index"** to each `SOURCE_ARCHITECTURE.md` (the original mod's own docs and their paths).
7. **Resolve the 16-bit sync claim** (`staging/09` H-04) before it propagates into a GUI recipe.

---

## Part 4 — Verdict

- The framework **successfully guided** an independent, documentation-only review of Refined Storage and enabled **correct retrieval** of previously solved problems (S1–S8) without source reading or rediscovery.
- Retrieval was **reliable but not always fast**: multi-record patterns and closely-related fixes needed cross-file assembly, and the two competing ports required explicit disambiguation.
- The framework correctly **preserved** the port's contradictions and did **not** present unverified work as complete.
- **Neither Refined Storage port is complete or fully verified**; the framework documents this accurately.

*No mod source code was changed. This report adds evidence for the framework audit (`staging/09_FRAMEWORK_AUDIT.md`).*
