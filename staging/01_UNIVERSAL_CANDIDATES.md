# 01 — UNIVERSAL CANDIDATES
### Cross-mod relationship analysis — Category A (Universal Knowledge)

- **Scope:** solutions and principles **demonstrated to apply broadly** to Minecraft 1.8.9 Forge mod porting.
- **Inputs:** the 216 extraction records in `staging/extractions/` (IDs cited inline), `staging/_audit/` reports, and the original port documents.
- **No implementation performed.** This is analysis only; final documentation is not written here.
- **Empty-result discipline:** a pattern is listed as a *candidate* only when it appears in **≥2 independent mods** (preferably with **≥2 different source versions**) **and** its root cause is independently corroborated. Weakly evidenced patterns are listed as `PROVISIONAL` and not promoted.

## 0. How candidates were assessed

Each candidate below follows the requested comparison: (1) originating mods; (2) original problem in each; (3) root-cause comparison; (4) solution comparison; (5) equivalence verdict; (6) differences/limitations; (7) verification. Contradictions are flagged and left unresolved.

**Equivalence vocabulary**
- `ENGINE-EQUIVALENT` — same underlying 1.8.9/Forge engine fact; solutions are mechanically the same (strongest).
- `FUNCTIONALLY-EQUIVALENT` — different code, same reliable outcome.
- `ANALOGOUS` — same class of problem, solutions differ in detail; not proven interchangeable.
- `PROVISIONAL` — plausible but documented in too few independent places.

## 1. Candidate index

| ID | Pattern | Subsystem | Originating mods | Equivalence | Strength |
|---|---|---|---|---|---|
| U-001 | Explicit reobf + two-direction `javap` gate | Build/verify | IC2, RS-B, BuildCraft, AE1 | ENGINE-EQUIVALENT | Strong |
| U-002 | Deploy-before-smoke + both-sides hash receipt | Build/verify | Baubles, RS, Thermal, IC2, DartCraft, AA | FUNCTIONALLY-EQUIVALENT | Strong |
| U-003 | Clean-build discipline; never bare `clean` | Build | AA, Thermal, BuildCraft, IC2, Friendly Chests, AE1, DartCraft, RS-B | ENGINE-EQUIVALENT | Strong |
| U-004 | Toolchain pinning + offline mirror | Build | AA + 7 others; Mekanism (mirror) | ENGINE-EQUIVALENT | Strong |
| U-005 | Model JSON: `parent` XOR `elements`; `builtin/generated`; `block/cube` | Models | BuildCraft, IC2, Thermal, AA, AE1, OpenBlocks, RS, EU | ENGINE-EQUIVALENT | Strong |
| U-006 | Explicit `display` transforms for items | Models/items | AE1, OpenBlocks, RS, EU, IC2, Thermal, DartCraft, BuildCraft | ENGINE-EQUIVALENT (mechanism) | Strong |
| U-007 | Single stitched atlas + explicit `TextureStitchEvent.Pre`; no duplicate sprite | Rendering | AE1, OpenBlocks, Thermal, RS | ENGINE-EQUIVALENT | Strong |
| U-008 | `missingno` root causes: case / asset-domain / path | Models | EU, Mekanism, RS, IC2 | ENGINE-EQUIVALENT | Strong |
| U-009 | Model bake keyed by blockstate; register every item variant | Models | IC2, RS, BuildCraft, OpenBlocks, Thermal | FUNCTIONALLY-EQUIVALENT | Strong |
| U-010 | Client/server separation: proxies, `@ObjectHolder` force-load, side stripping | Client/server | Mekanism, IC2, BuildCraft, Baubles | ENGINE-EQUIVALENT | Strong |
| U-011 | 1.8.9 registration model: no `RegistryEvent`; `GameRegistry`+`setRegistryName`; lowercase; models end of preInit | Registries | Baubles, AA, IC2, AE1, Thermal, BuildCraft | ENGINE-EQUIVALENT | Strong |
| U-012 | Networking: `SimpleNetworkWrapper` + main-thread scheduling | Networking | BuildCraft, DartCraft, AE1, Thermal, offhand, Mekanism | ENGINE-EQUIVALENT | Strong |
| U-013 | `ItemStack` has no `isEmpty()`/`EMPTY`; private NBT | Items | Baubles, AA, IC2, RS, offhand, Thermal | ENGINE-EQUIVALENT | Strong |
| U-014 | Forge 1.8.9 events expose public fields, not getters | Events | Baubles, JEI, Thermal, BuildCraft | ENGINE-EQUIVALENT | Strong |
| U-015 | `getWorldTime()` (time-of-day) vs `getTotalWorldTime()` (monotonic) | TileEntity/world | BuildCraft, Thermal, LP(plan) | ENGINE-EQUIVALENT | Strong |
| U-016 | Energy: no Forge Energy; substitute RF/mod-local; decouple from version-unstable API base | Energy | AA, RS, EU, Thermal, Mekanism | FUNCTIONALLY-EQUIVALENT | Strong |
| U-017 | Registry→asset coverage lint before deploy | Models/build | AA, Mekanism, RS, IC2 | FUNCTIONALLY-EQUIVALENT | Medium |
| U-018 | Capital-`Forge` dependency id; case-sensitive registry/resource names | Registries/assets | Baubles, EU, Mekanism | ENGINE-EQUIVALENT | Strong |
| U-019 | Access-transformer re-derivation when MCP mappings change | AT/coremod | JEI, Friendly Chests, offhand | ENGINE-EQUIVALENT | Medium |
| U-020 | Guard optional integrations behind `isModLoaded` + stubs | Compatibility | AA, DartCraft, RS, Thermal | FUNCTIONALLY-EQUIVALENT | Medium |
| U-021 | Chunk-existence guard before neighbour/BFS probing | TileEntity/world | AE1, IC2 | ANALOGOUS | Medium |
| U-022 | Tile sync: `S35` description packet because 1.8.9 has no update-tag / chunk packets carry only `writeToNBT` | Networking/TE | EU, RS, AE1, Thermal, BuildCraft | ENGINE-EQUIVALENT | Strong |
| U-023 | Render layer / alpha correctness for non-opaque textures | Rendering | EU, Thermal, OpenBlocks | ENGINE-EQUIVALENT | Medium |
| U-024 | `GlStateManager` for all TESR rendering (1.8.9 caches GL state) | Rendering | BuildCraft, IC2, AA, EU | ENGINE-EQUIVALENT | Strong |

---

## 2. Candidate detail

### U-001 — Explicit reobfuscation + two-direction `javap` gate
- **Originating mods (source→1.8.9):** IC2 Classic (1.7.10); Refined Storage Tree B (1.11.2); BuildCraft (1.5.2); AE1 (1.5.2/1.6.4).
- **Original problem:** ForgeGradle 2.1 `:reobfJar` inside `gradlew build` can silently no-op; `runServer`/`runClient` rewrite `build/libs` **unmapped**; stale incremental state yields MIXED jars. Production `NoSuchMethodError`/`AbstractMethodError` crashes, e.g. `ItemBuildCraft.setCreativeTab` (BUILD-002/003/004/010).
- **Root-cause comparison:** Independent documents converge on the same FG 2.1 behaviour (run tasks repack unmapped; build-embedded reobf not guaranteed). IC2 vs RS-B describe it from different source versions but the engine fact is identical. **Corroborated.**
- **Solution comparison:** All adopt: `clean` (subdirs) + full build → **explicit** `reobfJar` → two-direction `javap` (mapped call *present* AND MCP names *absent*) → hash → deploy with no Gradle in between. RS-B adds "scan twice" (BUILD-006). Mechanically the same across mods.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Differences/limitations:** BuildCraft/AE1 add the inherited-call limitation (BUILD-010): reobf does not remap calls whose `invokevirtual` owner is the mod class; must call through `super`/MC-typed reference. The javap gate must therefore include a probe class that overrides a vanilla method.
- **Verification:** RUNTIME_VERIFIED for the failure (production crashes); BUILD_VERIFIED for the remedy (two-direction `javap`, byte-scan twice). Evidence: IC2 `KNOWN_ISSUES.md`; RS-B `PORTING_STATUS.md`; BuildCraft `FINAL_REPORT.md`; AE1 `getWorld` `AbstractMethodError`.
- **Conflicts:** RS-B reports the RF collision "unfounded" in one place while proving a version-specific break in another (see 07). Not about the reobf gate itself.

### U-002 — Deploy-before-smoke ordering + both-sides hash receipt
- **Originating mods:** Baubles (1.12.2), Refined Storage (1.9.4/1.11.2), Thermal Expansion (1.5.2/1.7.10), IC2 Classic (1.7.10/1.10.2), DartCraft (1.5.2), Actually Additions (1.11.2).
- **Original problem:** A build/deploy mismatch ships a jar that was not the one verified; a dev smoke repack changes the hash (BUILD-011/016/019/020).
- **Root-cause comparison:** Same cause (Gradle run-task repack + multiple Prism instances). Independent corroboration across six ports.
- **Solution comparison:** Record full SHA-256 of built jar and Prism copy, assert equality, deploy before smoke with no Gradle between verify and copy, use one verified Prism instance (BUILD-019).
- **Equivalence:** `FUNCTIONALLY-EQUIVALENT` (rituals differ in script but same gate).
- **Differences/limitations:** Windows/PowerShell scripting pitfalls (BUILD-021) affect how hashes are compared; DartCraft notes historical deploy-path changes.
- **Verification:** VERIFIED as a workflow rule across every audited port; hashes recorded. Refined Storage drive-disk visibility remained unconfirmed despite hash-verified deploys (BUILD-020; `UNVERIFIED` for that specific client question).

### U-003 — Clean-build discipline; never bare `gradlew clean`
- **Originating mods:** Actually Additions, Thermal Expansion, BuildCraft, IC2 Classic, Friendly Chests, AE1, DartCraft, Refined Storage B.
- **Original problem:** Incremental packaging ships jars missing assets; `processResources` UP-TO-DATE while reobf repacks; stale `build/sources` not re-synced (BUILD-007/008/009).
- **Root-cause comparison:** Same FG 2.1 incremental/stale-source behaviour; DartCraft's "missingno in client, assets absent from jar" is the same class as EU's stale registration.
- **Solution comparison:** Delete only specific output subdirs (`build/classes`, `build/libs`, `build/resources`, `build/sources`) instead of `gradlew clean` (which nukes reusable decompiled MC sources); verify with `jar tf`.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Differences/limitations:** Some docs say "clean build" while others forbid `gradlew clean`; the *word* "clean" is overloaded (see 07, BUILD contradiction).
- **Verification:** VERIFIED as an environment rule; RUNTIME (missingno) + BUILD (jar `tf`) for the failure/fix.

### U-004 — Toolchain pinning + offline dependency mirror
- **Originating mods:** Actually Additions (contract repeated by Baubles, Friendly Chests, DartCraft, IC2 Classic, OpenBlocks, offhand, Refined Storage); Mekanism (offline mirror, reused by LP/AE1/BuildCraft forks).
- **Original problem:** Baseline pinned to a Forge patch absent from the offline cache; dead/http repositories; `runDir` collisions; non-UTF-8 javac (BUILD-001/012/014).
- **Root-cause comparison:** Identical environment; the toolchain contract is literally repeated verbatim across ports.
- **Solution comparison:** Forge `1.8.9-11.15.1.2318`, MCP `stable_22`, FG 2.1, Gradle 2.7, JDK 8, `runDir="run"`, `source/targetCompatibility=1.8`, offline `file://` Maven mirror (`PORTING/localrepo`, `local-maven/`), UTF-8 javac.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Differences/limitations:** Mirror contents differ per fork; Gradle 2.7 cannot use cache metadata written by newer Gradle.
- **Verification:** BUILD_VERIFIED (`BUILD SUCCESSFUL` with `--offline`; reobf javap samples). The decompile pipeline detail (BUILD-022) is `UNVERIFIED` (single source: brainstorming).

### U-005 — 1.8.9 JSON model rules (`parent` XOR `elements`; `builtin/generated`; `block/cube`)
- **Originating mods:** BuildCraft (1.5.2), IC2 Classic (1.7.10), Thermal Expansion (1.5.2/1.11.2), Actually Additions (1.11.2), AE1 (1.5.2), OpenBlocks (1.12.2), Refined Storage (1.11.2), Extra Utilities (1.7.10).
- **Original problem:** `JsonParseException: BlockModel requires either elements or parent, found both`; `item/generated`, `item/handheld`, `block/block`, and bare `cube` do not exist in 1.8.9 (MODEL-001/002/003/004; RENDER-017).
- **Root-cause comparison:** The same engine-level `ModelBlock.Deserializer` rule, independently observed in ≥5 ports.
- **Solution comparison:** Geometry models = `elements` only; variant/texture children = `parent` only; flat items parent `builtin/generated`; cubes parent `block/cube`; 3D item cubes are elements-only.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Differences/limitations:** `builtin/generated` carries no implicit hand transforms → must add explicit `display` (U-006). 1.8.9 has no `multipart` blockstates → expand into `variants`.
- **Verification:** VERIFIED (deterministic parser rejection + fixes across independent ports). No compile-only promotion.

### U-006 — Explicit `display` transforms for flat and block items
- **Originating mods:** AE1, OpenBlocks, Refined Storage, Extra Utilities, IC2 Classic, Thermal Expansion, DartCraft, BuildCraft.
- **Original problem:** Held/inventory models render full-size or mis-oriented; absent `display` = identity transform; 1.9+ `item/generated` implicit transforms do not exist (MODEL-018; RENDER-018).
- **Root-cause comparison:** Same 1.8.9 fact; OpenBlocks spent four fix loops chasing a non-existent `item/generated` file (RENDER-018) — an independently documented failure mode.
- **Solution comparison:** Copy the vanilla flat-item `display` block verbatim (thirdperson rot `[-90,0,0]`, trans `[0,1,-3]`, scale `0.55`; firstperson `[0,-135,25]/[0,4,2]/1.7`), or `block/cube`'s block-item display. Third-person block items may need roll 170 depending on symmetry (ITEM-014; RENDER-014).
- **Equivalence:** `ENGINE-EQUIVALENT` for the mechanism; the *numbers* are version- and geometry-specific.
- **Differences/limitations:** 1.12.2 wraps transforms in `thirdperson_righthand`; 1.8.9 uses `thirdperson`. Asymmetric vs symmetric geometry changes the roll (170 vs 0) — empirically determined (ITEM-014/RENDER-014), not universal per-se.
- **Verification:** VERIFIED — user-confirmed in-game appearance in OpenBlocks, RS, EU, IC2 (per documentation).

### U-007 — Single stitched atlas + explicit `TextureStitchEvent.Pre`; no duplicate sprite
- **Originating mods:** AE1, OpenBlocks, Thermal Expansion, Refined Storage.
- **Original problem:** Blocks and items share one atlas (`getTextureType()` gone); lazily-baked model textures never auto-stitch (`missingno`); registering the same file twice via distinct `ResourceLocation` objects orphans the first sprite (MODEL-011/014; RENDER-019).
- **Root-cause comparison:** Same 1.8.9 stitcher behaviour; independently documented incl. the string-vs-object `registerSprite` cache detail.
- **Solution comparison:** Register non-JSON textures on `TextureStitchEvent.Pre`; share one sprite object per file.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Differences/limitations:** `TextureStitchEvent.Pre` vs bake ordering is documented only conceptually (see 06).
- **Verification:** VERIFIED — OpenBlocks hopper nozzle fix; Thermal recurrence; AE1 texture registration.

### U-008 — `missingno` root causes: case / asset-domain / path
- **Originating mods:** Extra Utilities, Mekanism, Refined Storage, IC2 Classic.
- **Original problem:** Resource lookup in jars is case-sensitive; asset domain must equal the lowercased mod id; Windows case-insensitive FS hides the bug locally (MODEL-010).
- **Root-cause comparison:** Same engine/asset fact; Mekanism built an `asset-lint.ps1` that found the CTM case mismatches.
- **Solution comparison:** Lowercase asset tree and filenames; validate with an asset linter; point item JSONs at real texture files.
- **Equivalence:** `ENGINE-EQUIVALENT` (the *tooling* is per-mod).
- **Verification:** VERIFIED — EU asset-domain fix; Mekanism "0 missing (372 JSON files)"; IC2 sprite-name rule.

### U-009 — Model bake keyed by blockstate; register every item variant
- **Originating mods:** IC2 Classic, Refined Storage, BuildCraft, OpenBlocks, Thermal Expansion.
- **Original problem:** `ModelBakeEvent` is keyed by the **blockstate/modelled-state** `ModelResourceLocation`, not the model file; a dynamically produced MRL not registered via `registerItemVariants` has no baked model; wrong registry name silently installs nothing (MODEL-007/021/022; RENDER-005).
- **Root-cause comparison:** Same `ModelBakery`/registry-keyed bake; IC2's `"cable"` vs `"cableBlock"` regression and RS's `registerItemVariants` failure are the same class.
- **Solution comparison:** Install dynamic models against the exact registered block name + blockstate MRL; register every mesh-returnable MRL; ensure the `inventory` variant survives a custom `IStateMapper`.
- **Equivalence:** `FUNCTIONALLY-EQUIVALENT` (same gate, different call sites).
- **Differences/limitations:** MODEL-022/023 are PARTIALLY_VERIFIED (documented failure mode, not re-run).
- **Verification:** VERIFIED (IC2 user report + regression fix); PARTIALLY (RS).

### U-010 — Client/server separation: proxies, `@ObjectHolder` force-load, side stripping
- **Originating mods:** Mekanism, IC2 Classic, BuildCraft, Baubles.
- **Original problem:** `@SideOnly(CLIENT)` classes/members cause server `RuntimeException`/`NoClassDefFoundError`/`NoSuchMethodError`; `@ObjectHolder` classes are force-loaded with static initialisers; a removed static field leaves a dangling `<clinit> putstatic` (REG-001–006, 012; NET-010; MODEL-009).
- **Root-cause comparison:** Same FML `SideTransformer` + `ObjectHolderRegistry.findObjectHolders(Class.forName(...,true))` mechanism, documented in Mekanism and corroborated by IC2/BuildCraft.
- **Solution comparison:** Keep client-only types out of common/`@ObjectHolder` classes; move registration to client proxies; route server-reachable client calls through a side-aware proxy (BuildCraft `CoreProxy.getPackedLight`).
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Differences/limitations:** The `AttachCapabilitiesEvent.Item` nested-subscription asymmetry (REG-012/ITEM-009) remains **UNRESOLVED** (see 06/07) — an open branch of this pattern.
- **Verification:** BUILD_VERIFIED (server boot / log), not gameplay.

### U-011 — 1.8.9 registration model
- **Originating mods:** Baubles, Actually Additions, IC2 Classic, AE1, Thermal Expansion, BuildCraft.
- **Original problem:** `RegistryEvent.Register<Block/Item>`, `IForgeRegistryEntry`, `Capability.cast()`, and `ModelRegistryEvent` do not exist in 1.8.9; `@ObjectHolder` injection happens **after** preInit (REG-004/011/013/016; API-003; MODEL-020).
- **Root-cause comparison:** Identical 1.8.9 API surface, verified against decompiled sources (`[V]`) by multiple mods.
- **Solution comparison:** Register during preInit via `GameRegistry.registerBlock/registerItem` + `setRegistryName` (lowercase); bind models at the end of preInit; use `GameRegistry.findItem` inside preInit instead of holder fields.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Verification:** BUILD_VERIFIED; the model-binding timing is user-verified in several ports.

### U-012 — Networking: `SimpleNetworkWrapper` + main-thread scheduling
- **Originating mods:** BuildCraft, DartCraft, AE1, Thermal Expansion, offhand, Mekanism.
- **Original problem:** Legacy `@NetworkMod`/`IPacketHandler`/`Packet250CustomPayload` removed; handlers run on the netty thread; touching world/GUI state there causes NPE/disconnects; numeric packet ids cannot be reused as discriminators (NET-001/002/007/008; GUI-003).
- **Root-cause comparison:** Same Forge 1.8.9 netty codec + thread model. Mekanism's `GuiTeleporter.updateButtons` NPE and BuildCraft's `schedulePacketTask` are the same rule.
- **Solution comparison:** One `SimpleNetworkWrapper` per channel, `registerMessage(handler, class, discriminator, side)` in preInit; schedule via `MinecraftServer.addScheduledTask`/`Minecraft.addScheduledTask` chosen by `MessageContext.side`; fresh discriminators; one class per legacy packet with its numeric id as a payload field.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Differences/limitations:** 1.7.10 **target** has no server `addScheduledTask` → tick-drained queue (NET-003, AE1 1.7.10) — a source/target-version boundary, not 1.8.9. `sendUsePacket` drop (NET-006) is a single-mod undocumented assumption.
- **Verification:** BUILD_VERIFIED (javap call sites) + user-verified for Mekanism P0-7.

### U-013 — `ItemStack` empty semantics + private tag
- **Originating mods:** Baubles, Actually Additions, IC2 Classic, Refined Storage, offhand, Thermal Expansion.
- **Original problem:** No `ItemStack.isEmpty()`/`EMPTY`/`NonNullList`; empty slots hold `null`; `stackTagCompound` private; `getRegistryName()` returns `String` (API-002/009/011; ITEM-013).
- **Root-cause comparison:** Same 1.8.9 `ItemStack` shape, verified against decompiled sources.
- **Solution comparison:** Null-check; use `stack == null || stack.stackSize <= 0`; use NBT accessors; wrap `new ResourceLocation(getRegistryName())`.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Verification:** VERIFIED (source reads) + BUILD_VERIFIED (green builds).

### U-014 — Forge 1.8.9 events expose public fields, not getters
- **Originating mods:** Baubles, JEI, Thermal Expansion, BuildCraft.
- **Original problem:** `event.getWorld()`, `event.getModID()` etc. do not exist; data is in public fields (API-010).
- **Root-cause comparison:** Same 1.8.9 event classes; JEI had to backtrack (`BackgroundDrawnEvent`).
- **Solution comparison:** Read `event.world`, `event.modID`, `event.gui`, `event.itemStack`, etc.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Verification:** VERIFIED via `javap` in multiple ports.

### U-015 — `getWorldTime()` vs `getTotalWorldTime()`
- **Originating mods:** BuildCraft (1.5.2), Thermal Expansion (1.5.2/1.7.10), LogisticsPipes (plan only).
- **Original problem:** Machine timers/sync break at day wrap or under `/time`; `getWorldTime()` is time-of-day, `getTotalWorldTime()` monotonic (TE-007; API-013).
- **Root-cause comparison:** Same 1.8.9 split; BuildCraft hit it in three places; TE logged it (`S1-D8`).
- **Solution comparison:** Use `getTotalWorldTime()` for intervals/timers.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Differences/limitations:** LP's claim is plan/verification-matrix-level, **not** BUILD_VERIFIED (TE-007 note).
- **Verification:** BUILD_VERIFIED + smoke references (BuildCraft/Thermal).

### U-016 — Energy abstraction substitution and decoupling
- **Originating mods:** Actually Additions, Refined Storage, Extra Utilities, Thermal Expansion, Mekanism.
- **Original problem:** Forge Energy (`net.minecraftforge.energy`, `CapabilityEnergy`) does not exist in 1.8.9; embedded RF copies differ between mods (cross-mod classpath clash removes `EnergyStorage.setCapacity(int)`; interface-hierarchy inversion breaks `instanceof`) (ENERGY-001–004, 008–010).
- **Root-cause comparison:** Same absent-API fact; the clash is a *consequence* of vendoring, independently observed by RS-B (vs AA) and TE-B.
- **Solution comparison:** Substitute vendored RedstoneFlux 1.8 or a mod-local energy model; **decouple** the storage class from the cofh base (`EnergyStorageAdv` with no cofh references, own fields) and declare the full interface set (`IEnergyHandler`+`IEnergyReceiver`+`IEnergyProvider`) so it links against whatever RF copy wins the classpath.
- **Equivalence:** `FUNCTIONALLY-EQUIVALENT` (AA uses RF storage; RS/TE use `EnergyStorageAdv`; the decoupling principle is shared).
- **Differences/limitations:** TE-B's reflection fallback (ENERGY-005) is explicitly a **WORKAROUND**; the two TE copies document **different** fixes for the same classpath symptom (see 07).
- **Verification:** BUILD_VERIFIED + hash-verified deploys; interop retests were **pending** (not fully runtime-verified).

### U-017 — Registry→asset coverage lint
- **Originating mods:** Actually Additions, Mekanism, Refined Storage, IC2 Classic.
- **Original problem:** Registered blocks/items/variants can silently lack blockstate/model/texture/lang (MODEL-016).
- **Solution comparison:** Walk the registry and assert each asset exists; AA `tools/asset-lint.py` (0 errors, 93 orphan textures), Mekanism `asset-lint.ps1` (0 missing, 372 JSON files).
- **Equivalence:** `FUNCTIONALLY-EQUIVALENT` (tooling differs).
- **Verification:** VERIFIED as a gate; counts are doc/evidence claims. Mekanism has an internal contradiction about whether the linter exists (see 07).

### U-018 — Case sensitivity: capital-`Forge`, registries, resources
- **Originating mods:** Baubles, Extra Utilities, Mekanism.
- **Original problem:** `required-after:forge` (lowercase) fails on 1.8.9; registry names must be lowercase; asset domains/filenames are case-sensitive (API-001/004; MODEL-010/017).
- **Root-cause comparison:** Same 1.8.9 case-sensitive lookup behaviour.
- **Solution comparison:** `required-after:Forge@[11.15.1.2318,)`; lowercase registry/asset names; uppercase locale filenames.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Verification:** Runtime load failure observed then fixed (Baubles); asset-lint corroboration (Mekanism).

### U-019 — Access-transformer re-derivation on mapping change
- **Originating mods:** JEI (snapshot→stable_22), Friendly Chests, offhand.
- **Original problem:** AT entries reference SRG names that change with MCP mappings; `RenderItem.renderModel` moved packages and is private (MIXIN-011/014; BUILD-018).
- **Root-cause comparison:** Same mapping-change requirement; JEI's exact 6-vs-7 entry discrepancy is a documented conflict (07).
- **Solution comparison:** Re-derive ATs against the target mapping set; verify SRG via `joined.srg`; use `FMLAT` + `META-INF/*_at.cfg` wiring.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Verification:** BUILD_VERIFIED; Friendly Chests runtime "Loaded 3/7 rules".

### U-020 — Guard optional integrations behind `isModLoaded` + stubs
- **Originating mods:** Actually Additions, DartCraft, Refined Storage, Thermal Expansion.
- **Original problem:** Compat mods absent at compile time / in the test instance; direct references cause `NoClassDefFoundError` (COMPAT-004/006).
- **Root-cause comparison:** Same class-loading hazard; DartCraft's `TileForceEngineBC` `NoClassDefFoundError` is the concrete failure.
- **Solution comparison:** One compat class per integration, guarded by `Loader.isModLoaded(...)` (+ config flag), bodies reflective/no-op and try-caught; never bundle.
- **Equivalence:** `FUNCTIONALLY-EQUIVALENT`.
- **Differences/limitations:** "Reflection drift" across compat-mod versions is an acknowledged risk, **not verified** (DartCraft `M12_FEASIBILITY.md` §10).
- **Verification:** BUILD_VERIFIED; runtime guarded-load behavior documented, not independently re-tested.

### U-021 — Chunk-existence guard before neighbour/BFS probing
- **Originating mods:** AE1 (1.6.4→1.7.10), IC2 Classic (1.10.2→1.8.9).
- **Original problem:** Neighbour probing during `validate()` recursively loads chunks → `StackOverflowError` (TE-009; GUI-009).
- **Root-cause comparison:** Same recursion class; AE1's fix is at 1.7.10, IC2's at 1.8.9 — analogous but at different targets.
- **Solution comparison:** Guard with `ChunkProvider.chunkExists` (+ lazy rebuild) before probing; preserve exact BFS order where behavioural.
- **Equivalence:** `ANALOGOUS` (different target versions; not proven interchangeable).
- **Verification:** AE1 server smoke PASS; IC2 listed fixed. BUILD_VERIFIED/server-verified.

### U-022 — Tile sync via `S35` description packet; no update-tag
- **Originating mods:** Extra Utilities, Refined Storage, AE1, Thermal Expansion, BuildCraft.
- **Original problem:** 1.8.9 chunk packets carry only `writeToNBT`; `getUpdateTag`/`handleUpdateTag` are 1.9+; the `S35` handler applies data but does not re-render; source had no sync packets (TE-004/005; NET-004/009).
- **Root-cause comparison:** Same 1.8.9 sync model, independently documented.
- **Solution comparison:** Override `getDescriptionPacket`/`onDataPacket` to ship `writeToNBT`/`readFromNBT`; call `markBlockForUpdate`/`markBlockRangeForRenderUpdate` on live change; persist derived state in `write()` guarded by `hasKey`.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Verification:** User-verified (EU); hash-verified deploys with pending retest (RS).

### U-023 — Render layer / alpha correctness
- **Originating mods:** Extra Utilities, Thermal Expansion, OpenBlocks.
- **Original problem:** A transparent-trim sprite on the SOLID layer renders opaque seams; baked JSON has no per-layer alpha; item quads use stock src-alpha (RENDER-015; ITEM-011/016).
- **Solution comparison:** Set `getBlockLayer()=CUTOUT`/`TRANSLUCENT`; bake alpha into PNGs; use unshaded/colored quads where `RenderItem` overwrites vertex colour.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Verification:** Multiple user-verified fixes (EU M4/M10a).

### U-024 — `GlStateManager` for TESR rendering
- **Originating mods:** BuildCraft, IC2 Classic, Actually Additions, Extra Utilities.
- **Original problem:** TESR pass has entity GL lighting ON while BLOCK quads expect it OFF; naive newer-version GL code breaks (RENDER-006).
- **Solution comparison:** Use `GlStateManager` push/pop/translate/rotate/scale/lighting; `disableLighting` + alpha cutout around each batch, restored after.
- **Equivalence:** `ENGINE-EQUIVALENT`.
- **Differences/limitations:** The *exact* reason 1.8.9 needs it (caching root cause) is **not established** in the docs (RENDER-006/007 → see 06).
- **Verification:** Client-verified in BuildCraft/IC2 (documentation-asserted).

---

## 3. Contradictions affecting universal candidates (not resolved)

- **U-003 / "clean"**: some ports mandate `clean build`; others forbid bare `gradlew clean` (BUILD-008 contradiction). Investigation: clarify "delete specific build subdirs" vs the Gradle `clean` task in each port's wording. (→ 07)
- **U-016 / RF fixes**: Thermal Copy B documents two different fixes for the same classpath symptom (`FIX_SUMMARY.md` reflection fallback vs `PORTING_STATUS.md` `EnergyStorageAdv`). Investigation: confirm which fix shipped and test interop. (→ 07)
- **U-017 / asset linter**: Mekanism `TEST_MATRIX.md` says the linter is "not yet written" while `BUILD_AND_DEPLOY.md`/`PORTING_LOG.md` say it exists and reports 0 missing. Investigation: confirm the linter file exists and re-run. (→ 07)
- **U-005/U-006 / 1.8.9 held transforms**: `ITEM-014`/`RENDER-014` show roll 170 vs 0 is geometry-dependent; not a single universal number. No conflict, but a limitation to encode.

## 4. Open questions

- Which candidates hold across *all* source versions? The evidence is strongest for 1.7.10/1.5.2/1.9/1.10.2/1.11.2/1.12.2 → 1.8.9; 1.6.4→1.7.10 is a single (AE1) case.
- `U-019`/`U-021`/`U-023` rest on 2–3 mods each; more independent ports would strengthen them.
- The `@ObjectHolder`/`AttachCapabilitiesEvent.Item` asymmetry is an open branch that could invalidate part of U-010 if the mechanism is not general.

*Cross-reference: subsystem organisation is in `02_SUBSYSTEM_PATTERNS.md`; version deltas in `03_VERSION_SPECIFIC_KNOWLEDGE.md`; mod-only solutions in `04_MOD_SPECIFIC_KNOWLEDGE.md`.*
