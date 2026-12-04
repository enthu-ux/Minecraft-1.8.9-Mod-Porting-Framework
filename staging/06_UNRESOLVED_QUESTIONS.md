# 06 — UNRESOLVED QUESTIONS

### Minecraft 1.8.9 Mod-Porting Framework — Cross-Mod Analysis (Stage 2)

- **Date:** 2026-12-04
- **Inputs:** the 12 extraction files (`staging/extractions/*.md`), `00_INDEX.md`,
  `staging/_audit/_HARVEST_knowledge.md`, `staging/_audit/_HARVEST_crosscut.md`,
  `staging/00_DOCUMENTATION_INVENTORY.md`, and the original port docs cited inside each record.
- **Read-only:** No original document or source file was modified. This stage only collects open
  questions; it writes no final universal documentation.
- **Scope collected:** (a) every record stating "Root cause not established in the documentation";
  (b) every item under each extraction file's `## Open Questions` section; (c) records with
  `Verification` `UNVERIFIED` where no proven solution exists; (d) contradictions that block a
  resolution (cross-referenced, **never resolved**).
- **Not resolved:** contradictions are quoted and cross-referenced to
  `07_DOCUMENTATION_CONFLICTS.md`; they are not adjudicated here.

Every entry below states: **Open question** · **Known** · **Missing evidence** · **Investigation
required**. Subsystem IDs are `UQ-<subsystem>-n`.

---

## 0. Counts

| Measure | Count |
|---|---|
| Records stating a root cause is not established / unknown mechanism | ~16 |
| `## Open Questions` bullets across the 12 extraction files | 76 |
| Records whose `Verification` is `UNVERIFIED` (whole or partial) | 8 (`BUILD-020`, `BUILD-022`, `ITEM-004`, `ITEM-007`, `ITEM-013`, `API-007`, `MIXIN-012`, plus `RENDER-016`/AA UNVERIFIED-CLIENT) |
| Contradiction clusters that block a resolution | 15 (cross-referenced to `07_DOCUMENTATION_CONFLICTS.md`) |
| Cross-mod shared failure mechanisms left unproven as identical | ≥8 |

Counts derive from the extraction files only.

---

## 1. Build / Toolchain / Reobfuscation (`BUILD-`)

**UQ-BUILD-1 — Is the `:reobfJar`-inside-`build` no-op deterministic?** (`BUILD-002`)
- Open question: why does reobf under `gradlew build` sometimes no-op (IC2, Refined Storage) while
  extrautilities/Thermal describe successful in-build reobf?
- Known: the observable (silent unmapped jar / production `NoSuchMethodError`) is established and
  reproduced (`ic2 classic/KNOWN_ISSUES.md` §`## Build hygiene`; `refined storage porting project/PORTING/PORTING_STATUS.md` §`REOBF INCIDENT #3`).
- Missing evidence: the exact internal FG 2.1 mechanism (incremental `rangemap` staleness vs task
  ordering vs Gradle daemon state); no Gradle task-graph capture.
- Investigation required: build an IC2-style and an extrautilities-style tree, run `gradlew build`
  with `--info`/`--debug`, capture whether `:reobfJar` executes and what `rangemap` state it reads;
  diff the two. Then read the FG 2.1.3 `reobfJar` task source.

**UQ-BUILD-2 — Exact mechanism of the `runServer`/`runClient` repack.** (`BUILD-003`, `BUILD-004`)
- Open question: which Gradle task rewrites `build/libs` unmapped, and why?
- Known: the *effect* is proven (hash changes across smoke; classes revert to MCP;
  `runClient` behaves like `runServer`).
- Missing evidence: the task identity and mechanism.
- Investigation required: instrument a build to snapshot `build/libs` before/after each run task;
  inspect the FG `runServer`/`runClient` task definitions.

**UQ-BUILD-3 — `clean` semantics contradiction.** (`BUILD-008`; **contradiction**)
- Open question: is IC2's "run `clean` + full `build`" the Gradle `clean` (safe there?) or manual
  build-dir deletion?
- Known: ActuallyAdditions/Thermal/BuildCraft/Friendly Chests forbid bare `gradlew clean`
  (destroys `build/tmp/recompileMc`).
- Missing evidence: what IC2 actually ran.
- Investigation required: read the IC2 build scripts and log; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-BUILD-4 — `setupDecompWorkspace` policy.** (`BUILD-008` limitation)
- Open question: is `setupDecompWorkspace` safe when the MC sources are already present, or only
  when absent?
- Known: forbidden in most ports, yet Friendly Chests ran `setupDecompWorkspace --offline: BUILD
  SUCCESSFUL (8m53s)` and JEI ran it offline with "zero downloads".
- Missing evidence: whether it is conditional on source presence.
- Investigation required: reproduce on a tree with pre-extracted sources vs one without.

**UQ-BUILD-5 — Refined Storage message/packet count 17 vs 19.** (`BUILD-001`/`BUILD-013` Open Q 5; **contradiction**)
- Open question: is the artifact inventory 17 packets or 19 messages?
- Known: `FEATURES.md`/`ARCHITECTURE.md` say 17; `PORTING_STATUS.md` says 19 (`_audit/refined-storage.md` §P.1).
- Missing evidence: a jar inventory count.
- Investigation required: `jar tf` the built artifact and count message classes; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-BUILD-6 — RF/cofh classpath collision between the two RS trees.** (`BUILD-001`/`BUILD-013` Open Q 6; **contradiction**)
- Open question: does AA's newer RF copy win the classpath (Tree B's finding) or is the collision
  "unfounded" (Tree A `ASSUMPTIONS.md`)?
- Known: Tree B proved `setCapacity(int)` removal; Tree A says the fear was unfounded.
- Missing evidence: a classpath dump / controlled co-install.
- Investigation required: launch with both mods and dump the resolved `cofh.api.energy.EnergyStorage`
  class location; cross-reference `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-BUILD-7 — ForgeGradle version-string drift.** (`BUILD-001`/`BUILD-013` Open Q 7)
- Open question: does `ForgeGradle 2.1-SNAPSHOT` vs `2.1.3` change reobf behaviour?
- Known: RS build-proof says 2.1.3; JEI/others say 2.1/2.1-SNAPSHOT.
- Missing evidence: which was actually used and whether behaviour differs.
- Investigation required: read each `build.gradle`/wrapper cache; correlate with reobf incidents.

**UQ-BUILD-8 — AE1 `tools\build_verify.ps1` / `smoke_server.ps1` / `deploy_to_prism.ps1`.** (`BUILD-001`/`BUILD-013` Open Q 8)
- Open question: contents and pass criteria?
- Known: cited by `_audit/ae1-189.md`, but the `AE-1.8.9/PORTING/` tree is absent from the workspace.
- Missing evidence: the scripts themselves.
- Investigation required: locate the AE1 tree (possibly `archive/Applied Energistics 1/`), or mark
  the evidence as dangling.

**UQ-BUILD-9 — JEI "zero javac warnings" vs deprecation/unchecked notes.** (`BUILD-001`/`BUILD-013` Open Q 9; **contradiction**)
- Open question: were there zero warnings or standard notes?
- Known: `STATE.md` says zero; `PORTING_LOG.md` and compile logs show notes.
- Missing evidence: the verbatim build log.
- Investigation required: read `compile5.log`/`runClient1.log`; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-BUILD-10 — Why was the byte-scan read transient?** (`BUILD-006`)
- Open question: why did one scan return 0 on a file that contained hits seconds later?
- Known: symptom proven; remedy (scan twice + positive check) documented.
- Missing evidence: the cause of the transient read (filesystem buffering? AV?).
- Investigation required: reproduce with controlled timing; no root cause is given in any doc.

**UQ-BUILD-11 — decompile pipeline (`stable_22`; `BUILD-022`).**
- Open question: is the documented `joined.srg + CSVs → SpecialSource → Vineflower` pipeline valid?
- Known: documented in one project (`brainstorming/plan.md` §15) and corroborated for `stable_22`.
- Missing evidence: an independent reproduction; the secondary Forge-patched tree is "not buildable".
- Investigation required: run the pipeline once and compare output to the cached `recompileMc`
  sources; record jar hash. (`BUILD-022` is `UNVERIFIED`.)

**UQ-BUILD-12 — RS drive-disk visibility (`BUILD-020`; `NET-009`).**
- Open question: was the drive-disk render ever user-confirmed after the fix?
- Known: "DRIVE DISKS STILL UNCONFIRMED"; the user never confirmed testing the deployed jar.
- Missing evidence: a user retest against the confirmed size/hash.
- Investigation required: re-deploy the verified jar, require a fresh user test with the
  `1,572,134`/RS artifact identity confirmed.

---

## 2. Models / Blockstates / Textures (`MODEL-`)

**UQ-MODEL-1 — First-probe OpenBlocks item-file-lookup failure.** (`MODEL-024`; **root cause not established**)
- Open question: why did item model files fail to resolve in the first probe?
- Known: the `#inventory` theory is **REJECTED** (Forge strips `#.*`); the custom-loader `accepts()`
  prefix issue is proven.
- Missing evidence: the first probe's actual cause.
- Investigation required: re-read `openblocks/OpenBlocks-1.8.9/docs/PORTING_LOG.md` fix loops 1–4 in
  order; reproduce the probe; compare `accepts()` path vs Forge's `block/`-prefixed location.

**UQ-MODEL-2 — Duplicate-lang-key detail.** (`MODEL-027`; **root cause not established**)
- Open question: why did the duplicate lang key occur and how is it resolved at runtime?
- Known: BuildCraft's language audit flagged one duplicate; the extraction has no detail.
- Missing evidence: the key(s) and the resolution semantics (last-write vs flagged).
- Investigation required: read `BuildCraft …/FINAL_REPORT.md`/Phase 8 static audits.

**UQ-MODEL-3 — Exact deserializer class for "found both".** (`MODEL-001` Open Q 1)
- Known: `ModelBlock.Deserializer` (BuildCraft/Thermal) vs "1.8.9's deserializer" (IC2).
- Missing evidence: the exact 2318 class/signature.
- Investigation required: `javap` the 1.8.9 Forge `ModelBlock$Deserializer` and quote the throw.

**UQ-MODEL-4 — `builtin/generated` `gui`-perspective behaviour.** (`MODEL-002` Open Q 2)
- Open question: does the lack of implicit transforms also affect the `gui` perspective?
- Known: ports copied the whole vanilla `display` block.
- Missing evidence: a per-perspective comparison.
- Investigation required: render a flat item with no `display` and compare `gui`/`thirdperson`/`firstperson`.

**UQ-MODEL-5 — Exact accepted texture-size rule.** (`MODEL-012` Open Q 3)
- Open question: square only, or square power-of-two?
- Known: one doc says "square/power-of-two"; non-square non-animated is rejected.
- Missing evidence: a definitive stitcher rule.
- Investigation required: read the 1.8.9 `Stitcher`/`TextureMap` size checks.

**UQ-MODEL-6 — `TextureStitchEvent.Pre` ordering relative to the first bake.** (`MODEL-011` Open Q 4)
- Open question: when does `Pre` fire relative to the first bake, and does `ModelBakeEvent` retry
  stitching?
- Missing evidence: the event/bake ordering.
- Investigation required: instrument a client boot or read the Forge `TextureStitchEvent`/`ModelBakeEvent` sources.

**UQ-MODEL-7 — `StateMap`/`IStateMapper` interaction that suppresses the `inventory` variant.** (`MODEL-022` Open Q 5)
- Open question: the exact mechanism.
- Known: stated conceptually; `MODEL-022` is `PARTIALLY_VERIFIED`.
- Missing evidence: a reproduced bake.
- Investigation required: build a custom state mapper + block-backed item and observe the MRL resolution.

**UQ-MODEL-8 — Scope of batch asset fixes.** (`MODEL-002` limitation)
- Open question: which item JSONs were actually corrected (the "all 54/64 models" batch claims)?
- Missing evidence: a per-file diff.
- Investigation required: diff the source and port asset trees.

---

## 3. Rendering / TESR (`RENDER-`)

**UQ-RENDER-1 — `GlStateManager` state-coalescing behaviour.** (`RENDER-006`; **root cause not documented**)
- Open question: does `GlStateManager` actually cache/coalesce GL state observably in a TESR?
- Known: BuildCraft records only `GlStateManager` ↔ raw `GL11` equivalence as an **assumption**
  (`ASSUMPTIONS.md` A30). The docs do **not** document caching as verified.
- Missing evidence: the `GlStateManager` implementation.
- Investigation required: read the 1.8.9 `GlStateManager` source; confirm whether redundant calls
  are skipped.

**UQ-RENDER-2 — IC2 baked-vs-TESR brightness parity.** (`RENDER-009`)
- Open question: does the baked `FaceBakery` diffuse match the TESR's per-face neighbour light?
- Known: flagged unverified in `ic2 classic/RENDERING_MIGRATION.md` §Risks.
- Missing evidence: a measured comparison.
- Investigation required: render both paths and compare brightness per face.

**UQ-RENDER-3 — First IC2 baked-cable prototype failure.** (`RENDER-020`; **root cause not established**)
- Open question: what "broke things in-game"?
- Known: reverted (`e317d7d`→`c5bc977`); later accepted via `ISmartBlockModel`.
- Missing evidence: the failure symptom/mechanism.
- Investigation required: re-read `M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §Phase I; diff `e317d7d`
  against the later accepted migration.

**UQ-RENDER-4 — `getExtendedState` allocation cost at scale.** (`RENDER-004` Open Q)
- Open question: does allocation cost measurably matter during chunk rebuild?
- Known: "keep it allocation-light"; no measurements.
- Investigation required: profile a large-scale chunk rebuild.

**UQ-RENDER-5 — Thermal `R4` (light halo) and `R9` (tank fluid: TESR vs baked-fluid).**
- Open question: which approach is correct?
- Known: explicitly unresolved in `archive/thermal series/RENDERING.md` §R4/§R9.
- Investigation required: read those sections; decide per feature.

**UQ-RENDER-6 — OpenBlocks Fan baked model + GL-yaw root cause.** (`RENDER-007`; **never isolated**)
- Open question: why did the first Fan render path produce detached blades / fixed facing?
- Missing evidence: the mechanism.
- Investigation required: re-read the Fan fix-loop entries; reproduce.

**UQ-RENDER-7 — AA laser `RenderWorldLastEvent` and client visuals.** (`RENDER-016`; UNVERIFIED-CLIENT)
- Open question: does the replacement render correctly?
- Known: client visual check "pending"/"not yet verified in-game" (`_audit/actually-additions.md` §O).
- Investigation required: an agent/user client test.

**UQ-RENDER-8 — Extra Utilities M12/M13 render verification.** (`RENDER-001` limitation; **contradiction**)
- Open question: user-verified or committed-unverified?
- Known: `PORTING_STATUS.md` "All user-verified" vs `FEATURES.md` "committed, unverified" vs
  `PORTING_LOG.md` "PENDING".
- Investigation required: a fresh in-game test; cross-reference `07_DOCUMENTATION_CONFLICTS.md`.

---

## 4. Registration / Lifecycle / Events (`REG-`)

**UQ-REG-1 — Which `@ObjectHolder` members are provably safe vs unsafe?** (`REG-002` Open Q)
- Known: one worked example (`IStateMapper`/`ModelLoader`).
- Missing evidence: a systematic classification.
- Investigation required: enumerate `@ObjectHolder` classes and test class-load on a dedicated server.

**UQ-REG-2 — IC2 rev1 smoke crash evidence.** (`REG-006` Open Q)
- Open question: exact server exception text and the `Object[]` lazy-allocation code.
- Known: only "rev1 smoke crash" is cited.
- Investigation required: read the IC2 delta/log and reproduce.

**UQ-REG-3 — Precisely why `register(Class)` matches nothing.** (`REG-007` Open Q)
- Known: "inspects `java.lang.Class`'s methods".
- Missing evidence: the internal `EventBus` dispatch detail.
- Investigation required: read the 1.8.9 `EventBus` source.

**UQ-REG-4 — Nested `AttachCapabilitiesEvent.Item` asymmetry.** (`REG-012`/`ITEM-009`/`TE-016`; **unresolved; contradiction**)
- Open question: why does the nested-Item event never fire while nested-Entity works?
- Known: the parent+`instanceof` workaround works; `ARCHITECTURE.md` says "provably never fires",
  `PORTING_LOG.md` says "unresolved".
- Missing evidence: the dispatcher mechanism; no proof artifact for the "provably" claim.
- Investigation required: inspect `EventSubscriptionTransformer`/`EventBus` and the event class
  hierarchy on 2318; cross-reference `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-REG-5 — Whether the camelCase→snake_case `FMLMissingMappings` remap was ever implemented.** (`REG-014`/`TE-014`; **contradiction**)
- Known: `FEATURE_LEDGER.md` B1 "todo"; the naming decision was later "REVOKED — user curates";
  `ASSUMPTIONS.md` mission parameters still promise SAVE COMPAT via remaps.
- Missing evidence: the remap table (never quoted).
- Investigation required: read `FEATURE_LEDGER.md` B1 and the final registry names; determine which
  decision was executed; cross-reference `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-REG-6 — Does `GameData` lowercase the registry *name* (not just the mod-id domain)?** (`REG-015` Open Q)
- Known: `GameData.addPrefix` lowercases the active mod id.
- Missing evidence: the name handling and `GameRegistry.findBlock` behaviour on module-prefixed ids.
- Investigation required: read the 1.8.9 `GameData`/`GameRegistry` source.

**UQ-REG-7 — AE1 API_DELTA §3 two-bus details.** (`REG-008` Open Q)
- Known: the two-bus split; the harvested citation points to §3 without full text.
- Investigation required: read `archive/Applied Energistics 1/AE-1.8.9/PORTING/API_DELTA.md` §3.

---

## 5. Networking / Sync (`NET-`)

**UQ-NET-1 — Is "`sendUsePacket` dropped" safe for every item?** (`NET-006`; **root cause not established**; UNVERIFIED)
- Open question: is the server path always identical?
- Known: asserted ("the server runs the same path"), documented as an unverified assumption; no test.
- Missing evidence: a per-item path comparison.
- Investigation required: trace the XU item-use path client-side vs server-side, then test an item
  whose paths differ.

**UQ-NET-2 — Which bar-index map is authoritative for NET-005?** (`NET-005` Open Q)
- Open question: classic `S6-D3` fluid-index scheme vs archive 16-bar map; does any 1.8.9 path avoid
  the 16-bit truncation?
- Known: both maps exist; truncation is a vanilla wire property.
- Missing evidence: a single canonical map; a truncation-free path.
- Investigation required: read both Thermal trees' `sendGuiNetworkData` and the vanilla `S31`/`S30`
  packet classes.

**UQ-NET-3 — Was the RS drive-disk render ever user-confirmed after `markBlockRangeForRenderUpdate`?** (`NET-009`)
- Known: "DRIVE DISKS STILL UNCONFIRMED"; deploy+hash only.
- Investigation required: a user retest with confirmed artifact identity.

**UQ-NET-4 — Shared scheduler abstraction for 1.7.10 vs 1.8.9?** (`NET-003`/`NET-002` Open Q)
- Open question: should the framework expose a side-selecting scheduler with a 1.7.10 tick-drain fallback?
- Investigation required: design decision; compare AE1 1.7.10 queue vs 1.8.9 `addScheduledTask`.

**UQ-NET-5 — Which packet/TE classes still carry client-only member types (RISK-1)?** (`NET-010` Open Q)
- Known: `PartSidedPipe`/`Gas`/`InfuseType` candidates listed; no exhaustive list.
- Investigation required: audit all force-loaded classes on a dedicated server.

**UQ-NET-6 — Are the "blanket `addScheduledTask`" rule and the NET-007 NPE the same root cause for all mods?** (`NET-002`/`NET-007` Open Q)
- Known: coincidentally similar per-mod.
- Investigation required: classify each handler's threading; **do not assume cross-mod transfer**.

---

## 6. Energy / Capabilities / Compat (`ENERGY-`, `COMPAT-`)

**UQ-ENERGY-1 — Is the RS-B RF hierarchy inversion resolved at runtime with AA installed?** (`ENERGY-004` Open Q)
- Known: compile/link-verified (`javap`); "Awaiting user retest".
- Investigation required: an in-game AA→RS test.

**UQ-ENERGY-2 — Which fix actually resolved TE-B's `setCapacity` error?** (`ENERGY-005` vs `ENERGY-010`; **contradiction**)
- Open question: reflection workaround or `EnergyStorageAdv` subclass?
- Known: `FIX_SUMMARY.md` describes reflection; `PORTING_STATUS.md` §6 credits the subclass.
- Missing evidence: the final `TileMachineBase.java` and which change shipped.
- Investigation required: diff both docs against the deployed source; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-ENERGY-3 — Does the "alphabetically wins the classpath" claim hold generally?** (`ENERGY-003` Open Q)
- Known: asserted, not shown with a classpath dump.
- Investigation required: dump the resolved classpath with both mods installed; determine a
  deterministic way to force a specific RF copy.

**UQ-ENERGY-4 — Is the 1.8.9 capability API runtime-verified anywhere with a quoted test?** (`ENERGY-007` Open Q)
- Known: asserted at class level (`API_DELTA.md`); the initial "UNVERIFIED" risk was never closed.
- Investigation required: a runtime capability test with a quoted log.

**UQ-ENERGY-5 — Does `PlayerMainInvWrapper` fully cover player item-handler interop?** (`ENERGY-007` Open Q)
- Open question: are there other registered-but-unattached 1.8.9 capabilities that similarly return null?
- Investigation required: enumerate capabilities registered by Forge 2318 and check attachment.

**UQ-ENERGY-6 — Are the embedded APIs license-clear for redistribution?** (`ENERGY-008` Open Q)
- Known: RF LGPLv3 attribution recorded; StorageDrawers API license explicitly unresolved
  ("folder has no LICENSE seen", RS-B L7.6); no automated check cited.
- Investigation required: a license audit (also flagged in `00_DOCUMENTATION_INVENTORY.md` §8.4).

**UQ-ENERGY-7 — Did any port run a gameplay test WITH the optional mods present?** (`COMPAT-004` Open Q)
- Known: RS-B JEI restore "Awaiting user retest (WITH and WITHOUT JEI)"; most are compile/deploy.
- Investigation required: run the two JEI scenarios; run StorageDrawers/AA scenarios.

**UQ-ENERGY-8 — RS-B keep-soft-dep-vs-stub default never confirmed.** (`COMPAT-005`)
- Known: "defaulted, not confirmed" (`_audit/refined-storage.md` §O item 12).
- Investigation required: user confirmation.

**UQ-ENERGY-9 — Extra Utilities manifest correction after M4/M11 RF embed.** (`COMPAT-009` Open Q)
- Known: manifest partly stale; the "no shims" line predates the RF embed.
- Investigation required: read the final `DEPENDENCIES.md`.

**UQ-ENERGY-10 — JEI `getRecipes()` and javac-warning contradictions.** (`COMPAT-004` limitation; **contradiction**)
- Open question: does the 1.8.9 brewing registry have `getRecipes()`? Zero warnings or notes?
- Known: `FEATURE_LEDGER.md` F15 "NO getRecipes()" vs `PORTING_LOG.md` S5 "HAS getRecipes".
- Investigation required: read the 2318 `BrewingRecipeRegistry` source and the compile logs;
  cross-reference `07_DOCUMENTATION_CONFLICTS.md`.

---

## 7. TileEntities / World Data (`TE-`)

**UQ-TE-1 — Mekanism `shouldRefresh` exclusion list.** (`TE-002` Open Q 1)
- Known: `facing`/`active`/`recipe` are excluded because they come from `getActualState`.
- Missing evidence: the full property set and any other mod's equivalent list.
- Investigation required: read the Mekanism TE/property definitions.

**UQ-TE-2 — Is `RenderWorldLastEvent` universally the right `isGlobalRenderer` substitute?** (`TE-003` Open Q 2)
- Open question: cost at very large render counts?
- Investigation required: benchmark; compare to a cached per-TE approach.

**UQ-TE-3 — Which 1.8.9 TE classes need `markBlockRangeForRenderUpdate` from `onDataPacket`?** (`TE-004`/`TE-005` Open Q 3)
- Known: only Refined Storage documents a concrete set.
- Investigation required: enumerate client-visible TEs across ports; test re-render behaviour.

**UQ-TE-4 — Exact 1.8.9 NBT shape / any world-migration path for the `id`-string change.** (`TE-010` Open Q 4)
- Known: `ItemStack.writeToNBT` writes the inner item `id` as a registry-name String; SAVE_COMPAT = no.
- Missing evidence: the exact NBT shape and any migration path.
- Investigation required: dump 1.8.9 vs 1.9 item NBT; read the vanilla `ItemStack` NBT code.

**UQ-TE-5 — Was the Actually Additions rename performed at all?** (`TE-014` Open Q 5; **contradiction**)
- Known: contradictory; no remap table quoted anywhere.
- Investigation required: read `FEATURE_LEDGER.md` B1 and the final registry names; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-TE-6 — Base-TE registration failure exception / whether the fix was tested.** (`TE-020` Open Q 6)
- Known: "fixed by this audit"; no exception quoted.
- Investigation required: read `porting ic2c…/PORTING/AUDIT.md` #8 and reproduce the NBT failure.

**UQ-TE-7 — Client render-stripped metadata outside Friendly Chests.** (`TE-013` Open Q 7)
- Open question: do other ports hit the same client-metadata trap?
- Missing evidence: only one project documents it.
- Investigation required: grep other ports for `getBlockMetadata()` on the client.

**UQ-TE-8 — `chunkExists` guard version differences.** (`TE-009` Open Q 8)
- Known: the AE1 fix is a 1.7.10 port resource; the 1.8.9 form is asserted
  (`ChunkProviderServer.chunkExists + provideChunk`) but not shown as a completed 1.8.9 build.
- Investigation required: compile and test the guard on 1.8.9.

**UQ-TE-9 — OpenBlocks tank empty-drop root cause.** (`TE-011`; **unknown statically**)
- Open question: why does the world TE lookup inside `getDrops` observe nothing?
- Known: the break path provably calls the NBT-aware `getDrops` (javap `-c`); the stash workaround is
  robust.
- Investigation required: instrument `getDrops`/`harvestBlock` ordering on 1.8.9.

---

## 8. Mixins / ASM / AT (`MIXIN-`)

**UQ-MIXIN-1 — Why must a mixin never extend its own target?** (`MIXIN-005`; **root cause not established**)
- Known: the rule is empirical (startup crashes); extending the target's superclass is legal;
  "silent-skip suspicion" unproven.
- Missing evidence: the underlying Mixin mechanism.
- Investigation required: read MixinBooter 11.17/CleanMix 0.7.2 source; reproduce the crash with
  logging.

**UQ-MIXIN-2 — Which Mixin/CleanMix versions accept which refmap format?** (`MIXIN-002`/`MIXIN-003` Open Q 2; **contradiction**)
- Known: CleanMix 0.7.2 rejects classic refmaps; 1.10.2-era setups used them; the docs retain a
  contradictory "refmap field entry is load-bearing" note.
- Investigation required: test classic vs mixin-keyed refmaps across versions; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-MIXIN-3 — JEI AT entry count 6 vs 7.** (`MIXIN-014` Open Q 3; **contradiction**)
- Known: docs say 6; the file has 7 rules and the runtime log "Loaded 7 rules".
- Missing evidence: a corrected doc.
- Investigation required: count `jei_at.cfg` and reconcile the docs.

**UQ-MIXIN-4 — The exact "harvested Mojang-stable names, detected structurally" implementation.** (`MIXIN-012` Open Q 4; feature removed)
- Known: the triple-namespace matcher worked; the code was later deleted.
- Investigation required: recover from history (if any) or re-derive.

**UQ-MIXIN-5 — Does another extraction file own FML `SideTransformer` registration?** (`MIXIN-016` Open Q 5)
- Known: `MIXIN-016` is a cross-reference; REG-001/002/003 own the behaviour.
- Investigation required: confirm ownership; no action beyond cross-referencing.

**UQ-MIXIN-6 — Is the AP-less SRG-direct technique required on other FG/Gradle combinations?** (`MIXIN-001` Open Q 6)
- Known: only the FG 2.1 / Gradle 2.7 contract is evidenced.
- Investigation required: test on another toolchain.

**UQ-MIXIN-7 — Mixin package-ownership mechanism.** (`MIXIN-006` Open Q 7)
- Known: observed `IllegalClassLoadError`; the cause is inferred by the original author.
- Investigation required: read the Mixin class-loading gate.

---

## 9. Items / Inventory / Equipment (`ITEM-`)

**UQ-ITEM-1 — Nested `AttachCapabilitiesEvent.Item` mechanism.** (`ITEM-009` Open Q; see UQ-REG-4)

**UQ-ITEM-2 — First-person offhand placement.** (`ITEM-006` Open Q; **root cause not established**)
- Open question: why is it "too high/flat vs 1.9"?
- Known: third person fixed by the mirrored chain + `heldItemLeft=1`; first person uses a
  camera-attached render (logged deviation).
- Investigation required: continue the M5 tuning; compare against the 1.9 render chain.

**UQ-ITEM-3 — `copyInventory` clone-on-death/dimension.** (`ITEM-004` Open Q)
- Known: accepted on code-equivalence only; no runtime line.
- Investigation required: a runtime death/dimension test.

**UQ-ITEM-4 — Offhand `storeItemStack` pickup-merge.** (`ITEM-007`; UNVERIFIED)
- Known: explicitly deferred ("M-later"); no test.
- Investigation required: implement + test, or accept the documented gap.

**UQ-ITEM-5 — Offhand GUI texture-override pixel description.** (`ITEM-005` Open Q; **contradiction**)
- Known: an 18×18 block at (76,61) vs the full (75,7)-(170,78) block.
- Investigation required: inspect the actual `inventory.png` diff; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-ITEM-6 — Does the 170 third-person roll generalise?** (`ITEM-014` Open Q)
- Known: "asymmetric → 170, symmetric → 0" is empirical; no formula.
- Investigation required: test additional asymmetric/symmetric models.

**UQ-ITEM-7 — Inventory-brightness runtime parity.** (`ITEM-016` Open Q; UNVERIFIED link)
- Known: EU M3e names it the "only unverified-at-runtime link"; the fix took multiple passes.
- Investigation required: an in-game brightness comparison.

---

## 10. GUI / Containers (`GUI-`)

**UQ-GUI-1 — Is the offhand HUD-slot "code-drawn frame" the same as the `getSlotTexture` path?** (`GUI-002` Open Q; **contradiction**)
- Known: `RENDERING.md` says "not code-drawn frames"; `PORTING_LOG.md` §M5 says "code-drawn frame".
- Investigation required: read both and the final client code; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-GUI-2 — Final user verdict on DartCraft `F935907D`.** (`GUI-004` Open Q)
- Known: verdict PENDING; `TESTING.md` M08 tab checklist unchecked.
- Investigation required: a user test.

**UQ-GUI-3 — User-test confirmation for GUI-005/GUI-006 beyond deploy/hash.** (`GUI-005`/`GUI-006` Open Q)
- Known: hash-verified / smoke; some client-verified.
- Investigation required: a confirmed user test.

**UQ-GUI-4 — Does the `SlotItemHandler` direct-field rule apply to all Forge slot subclasses?** (`GUI-008` Open Q)
- Investigation required: read the 1.8.9 `SlotItemHandler`/`Slot` source and test subclasses.

**UQ-GUI-5 — Should the framework expose a shared "guard unloaded chunk before neighbour probe" helper?** (`GUI-009` Open Q)
- Known: BFS order preservation required only for BuildCraft's pump (per the record).
- Investigation required: design decision + cross-mod confirmation.

**UQ-GUI-6 — Is there a documented GUI-layout-diff tool?** (`GUI-002`/`GUI-007` Open Q)
- Known: ad-hoc ImageIO scripts only.
- Investigation required: none in the corpus; proposal only.

---

## 11. Worldgen Determinism (`WORLDGEN-`)

**UQ-WORLDGEN-1 — Bug-for-bug vs fix-defects policy.** (`WORLDGEN-008` Open Q; **unresolved contradiction**)
- Known: `plan.md` §16.3 vs §1/§16.1; the Deviation Registry is currently empty.
- Missing evidence: a reconciled policy.
- Investigation required: decide per the framework's mission; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`. Do **not** present either as settled.

**UQ-WORLDGEN-2 — 1-block ore-edge diff cause.** (`WORLDGEN-016` Open Q)
- Known: seed 0/12345 (512,512), seed -7 (100,-50) differ; "still open" (session 32).
- Investigation required: dump the differing chunks and trace the `WorldGenMinable` ellipsoid math
  (the `SIN_TABLE` fix was a latent bug, not the cause).

**UQ-WORLDGEN-3 — `heightMapMinimum` and skylight/block-light arrays not ported.** (`WORLDGEN-005` Open Q)
- Known: they belong to `light_parity`; `worldgen_parity` compares pre-decoration.
- Investigation required: port + build a `light_parity` harness.

**UQ-WORLDGEN-4 — Corpus coverage gaps.** (`WORLDGEN-004`/`WORLDGEN-005` Open Q)
- Known: `terrain_parity` misses `ice`/`red_sandstone`; `caves_parity` misses ravine-top-block and
  mesa-floor-meta; the lava-spring/cascade fixture is excluded.
- Investigation required: add fixture chunks that reach those branches.

**UQ-WORLDGEN-5 — `nextGaussian` and `MathHelper.atan2` deferred (fdlibm).** (`WORLDGEN-020` Open Q)
- Known: depend on Java `StrictMath.log`/fdlibm tables.
- Investigation required: implement/pin an fdlibm-equivalent `log`/`atan2`.

**UQ-WORLDGEN-6 — Actual `HashMap` treeification deliberately unmodelled.** (`WORLDGEN-001` Open Q)
- Known: parity relies on no modelled map reaching 8+ entries in a bin at capacity ≥ 64;
  `treeifyBin` early resize is modelled.
- Investigation required: prove no modelled map reaches treeification, or model it.

**UQ-WORLDGEN-7 — Actually Additions worldgen not ported.** (`WORLDGEN-018` Open Q)
- Known: M7 worm/lush caves/villages "not started"; the "cascading world gen" fix is an upstream note.
- Investigation required: port + verify against the r110 authority.

**UQ-WORLDGEN-8 — Layers-heightmap ordering.** (`WORLDGEN-016`)
- Open question: whether the port's ordering matches vanilla for layers/heightmap.
- Known: only partial; `ice`/`red_sandstone` uncovered.
- Investigation required: compare against a fresh oracle dump.

---

## 12. Vanilla / Forge API Traps (`API-`)

**UQ-API-1 — Exact `LanguageRegistry` lookup/regex line.** (`API-004` Open Q)
- Known: quoted in prose only.
- Investigation required: read the 1.8.9 `LanguageRegistry` source.

**UQ-API-2 — `PotionShiftGuard` runtime behaviour.** (`API-007`; **UNVERIFIED**)
- Open question: does the reflection workaround work, and on unusual screens/effect counts?
- Known: `1.8.9fix/docs/TESTING.md` matrix blank; `CHECKPOINTS.md` "untested live".
- Investigation required: run the potion-shift test matrix.

**UQ-API-3 — Exact `displayGuiScreen(null)` interception code.** (`API-006` Open Q)
- Known: `GuiOpenEvent` is the interception point; the hold-screen lifecycle is documented.
- Missing evidence: the exact source (JoinGuard thresholds); multiplayer edge cases not exhaustively tested.
- Investigation required: read `1.8.9fix` source; test multiplayer edge cases.

**UQ-API-4 — Exact `ForgeHooks.onPickBlock` source lines / second `getPickBlock` overload.** (`API-008` Open Q)
- Investigation required: read the 2318 `ForgeHooks` source.

**UQ-API-5 — The event-field list is a non-exhaustive union.** (`API-010` Open Q)
- Investigation required: enumerate all `MinecraftForge.EVENT_BUS` event classes and their fields via `javap`.

**UQ-API-6 — Thermal Expansion bar-count contradiction (16 vs "bars 20–25").** (`API-012` Open Q; **contradiction**)
- Known: only the capacity-first 16-bit split is consistent.
- Investigation required: read both Thermal index maps; cross-reference
  `07_DOCUMENTATION_CONFLICTS.md`.

**UQ-API-7 — `getWorldTime`/`getTotalWorldTime` ownership.** (`API-013` Open Q)
- Known: `TE-007` owns it; `API-013` is a cross-reference.
- Investigation required: none (de-duplicate).

---

## 13. Contradictions that block a resolution (cross-referenced, not resolved)

> Full catalogue: `07_DOCUMENTATION_CONFLICTS.md` (not yet created at analysis time). Listed here
> only where the contradiction blocks a technical resolution.

| # | Contradiction | Records/docs | Blocking effect |
|---|---|---|---|
| C1 | `clean` (+full build) vs "never `gradlew clean`" | `BUILD-008`; IC2 vs AA/Thermal/BC/Friendly Chests | Cannot state one canonical clean rule |
| C2 | Tree B vs Tree A on RF classpath collision | `ENERGY-003`; `ENERGY-009`; `COMPAT-008` | Opposite conclusions on the same mechanism |
| C3 | TE-B fix: reflection (`ENERGY-005`) vs `EnergyStorageAdv` (`ENERGY-010`) | `archive/thermal series/…FIX_SUMMARY.md` vs `PORTING_STATUS.md` §6 | Two mutually exclusive fixes for one symptom |
| C4 | Nested `AttachCapabilitiesEvent.Item`: "provably never fires" vs "unresolved" | `REG-012`/`ITEM-009`; `ARCHITECTURE.md` vs `PORTING_LOG.md` | Mechanism cannot be stated as fact |
| C5 | AT entry count 6 vs 7 | `MIXIN-014`; docs vs `jei_at.cfg`/log | Doc/actual mismatch |
| C6 | JEI `getRecipes()` absent vs present; zero vs non-zero javac warnings | `COMPAT-004`; `FEATURE_LEDGER.md` F15 vs `PORTING_LOG.md` S5; `STATE.md` vs compile logs | Brewing-feature and build-cleanliness claims unresolved |
| C7 | Drum roll 0 vs 170; spike renderType -1 vs 3 | `RENDER-014`/`ITEM-014`; `_audit/extrautilities.md` §P4/P5 | Held-transform rule stated inconsistently |
| C8 | Lighting: `RENDERING.md` "baked models cannot blend" vs `STATE.md` "that claim is false" | `_audit/thermal-expansion.md` §P | Blending capability unresolved |
| C9 | AA status M1 "not started" vs M1 r28 in progress; version r28 vs r31 | `_audit/actually-additions.md` §P | Current-state ambiguity |
| C10 | Naming strategy: snake_case rename required vs REVOKED; remap needed vs not needed | `REG-014`/`TE-014` | Save-compat cannot be answered |
| C11 | M12/M13 verification three-way conflict (EU) | `_audit/extrautilities.md` §P1 | Milestone completeness unresolvable |
| C12 | OpenBlocks `ARCHITECTURE.md` `## Open` vs `## Decided`/KNOWN_ISSUES closures | `_audit/openblocks.md` §P | Open/closed status contradictory |
| C13 | Phantom/competing ports (RS A↔B, Thermal A↔B, IC2 1.7.10↔1.10.2) | `00_DOCUMENTATION_INVENTORY.md` §7 | No authority named |
| C14 | "registered/complete" vs "awaiting test" statuses (Baubles, Friendly Chests, Refined Storage A, OpenBlocks #8, Tinkers) | multiple | Completion claims unverifiable |
| C15 | `MekanismAll` jar loaded in crash reports vs "not deployed" | `ENERGY-001`/`TE-001`; `mekanism.md` §P item 8 | Deployed-artifact identity unresolved |

Rule applied: none of these is resolved here; each is quoted with both sides elsewhere.

---

## Investigation Needed

Prioritised (highest first). Items 1–4 also appear at the top of `05_REJECTED_APPROACHES.md`.

1. **Establish the mechanism behind the two "root cause not established" in-game failures with the
   greatest re-attempt risk:** `RENDER-020` (first IC2 baked-cable prototype) and `MODEL-024`
   (first-probe OpenBlocks file lookup). Both are explicitly flagged as "not a proof" and both
   concern paths later re-attempted/accepted. Re-read the original logs and diff the commits.
2. **Resolve the two mutually-contradicting fix records C3 and C4** (`ENERGY-003`/`ENERGY-005`/
   `ENERGY-010`; nested `AttachCapabilitiesEvent.Item` `REG-012`/`ITEM-009`/`TE-016`). Read the
   original docs side by side and inspect the shipped code; record both positions in
   `07_DOCUMENTATION_CONFLICTS.md`. **Do not pick a winner without code/test evidence.**
3. **Toolchain determinism (UQ-BUILD-1/2/3/4).** Reproduce `:reobfJar` no-op and the run-task
   repack; settle the `clean` and `setupDecompWorkspace` contradictions with experiments.
4. **Verification gaps with high uncertainty:** RS drive disks (`UQ-BUILD-12`/`UQ-NET-3`),
   AA client visuals (`UQ-RENDER-7`), `PotionShiftGuard` (`UQ-API-2`), offhand first-person
   (`UQ-ITEM-2`), offhand pickup-merge (`UQ-ITEM-4`), `copyInventory` clone (`UQ-ITEM-3`).
   Each needs a real client/server run with deployed-artifact identity confirmed.
5. **Runtime-verify the capability API and player attachment claims** (`UQ-ENERGY-1/4/5`) with
   quoted logs, and check for other registered-but-unattached capabilities.
6. **Reconcile the RF classpath-order claim** (`UQ-ENERGY-3`/`UQ-BUILD-6`) with a real classpath dump.
7. **Read the 1.8.9 Forge/vanilla sources for the concrete API gaps** (`UQ-MODEL-3/5/6`,
   `UQ-RENDER-1`, `UQ-REG-3/6`, `UQ-API-1/4/5`, `UQ-GUI-4`, `UQ-MIXIN-1/2/7`). Most are one
   `javap`/source read away from resolution.
8. **Worldgen residual gaps** (`UQ-WORLDGEN-2/4/5`): port the block-update subsystem, add the
   missing fixture chunks, and implement the fdlibm `log`/`atan2`.
9. **Do not assume cross-mod transfer.** Every recurring failure class (toolchain no-op reobf,
   `builtin/generated`, `block/block`, `register(Class)`, RF clash, side-stripping, `getWorldTime`)
   must be independently confirmed in each mod before any framework-level consolidation
   (`_HARVEST` rule; `00_INDEX.md` §1).
10. **Create/complete `07_DOCUMENTATION_CONFLICTS.md`** and link each C1–C15 cluster to its records;
    this file deliberately does not resolve them.
