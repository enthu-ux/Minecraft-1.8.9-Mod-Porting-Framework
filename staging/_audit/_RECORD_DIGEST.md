
########## FILE: 01_build_toolchain_reobf.md ##########
### BUILD-001 - Toolchain pinning: Forge 11.15.1.2318 + MCP `stable_22` + ForgeGradle 2.1 + Gradle 2.7 + JDK 8
MOD: ActuallyAdditions (contract repeated by Baubles, Friendly Chests, DartCraft, IC2 Classic, OpenBlocks, Offhand, Refined Storage (bo...
ORIG: 1.11.2 (ActuallyAdditions); others 1.5.2 / 1.7.10 / 1.9... | TARGET: 1.8.9
UNIV: Yes — this is the recurring task-wide toolchain contract across every 1.8.9 port.
CAUSE: Baseline pinned to a Forge patch level absent from the machine's offline Gradle cache; using dead/http-only repositories; a `runDir` that collides with the IDE project directory.
FIX: Re-pin the whole contract to: Forge `1.8.9-11.15.1.2318-1.8.9`, MCP mappings `stable_22`, https repositories (`mavenCentral` + `maven.minecraftforge.net`), `runDir = "run"`, explicit `source/targetCompatibility = 1.8`. "**Behavioural impact**: none. Same mod, ...
FAILED: None documented as a deliberate failed attempt; the inherited r26 configuration itself is the incorrect baseline.
VERIFY: BUILD_VERIFIED — `evidence/build-2318-baseline.log` reports `BUILD SUCCESSFUL` with `--offline`, and `evidence/reobf-javap-sample.txt` shows the expected `func_*`/absent dev names.
### BUILD-002 - ForgeGradle 2.1 `:reobfJar` inside `gradlew build` can silently no-op (explicit reobf required)
MOD: IC2 Classic (upstream 1.7.10); also Refined Storage TREE B
ORIG: 1.7.10 (IC2 Classic) / 1.11.2 (Refined Storage TREE B) | TARGET: 1.8.9
UNIV: Strongly implied for all FG 2.1 + Gradle 2.7 1.8.9 projects (both IC2 Classic and Refined
CAUSE: Established (per docs): FG 2.1 `reobfJar` inside `gradlew build` "silently no-ops (it only remapped when run EXPLICITLY via `gradlew reobfJar`)"; "manual build/ dir deletes (no `clean`) leave stale rangemap state." So the observable behaviour (silent unmapped ...
FIX: Run `clean` + full `build`, then an **explicit** `gradlew reobfJar` before every deploy; for Refined Storage, explicit `reobfJar` had to be run after every `runServer`/`runClient` too. Verify with a wide two-direction `javap` and a byte-scan of MCP-named calls...
FAILED: - Trusting `:reobfJar` "ran" alone (`ic2 classic\KNOWN_ISSUES.md`: "Never trust `:reobfJar` 'ran' alone"). - A re-run of reobf inside `gradlew build` (`refined storage`: ...
VERIFY: RUNTIME_VERIFIED for the failure (production `NoSuchMethodError` crash reproduced), plus BUILD_VERIFIED for the remedy (explicit-reobf jar confirmed by two-direction javap / byte-s...
### BUILD-003 - MIXED reobf jars from stale incremental build state (partial SRG / partial MCP)
MOD: IC2 Classic (1.7.10 → 1.8.9)
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: Yes for any port that runs `runServer`/`runClient` smoke against the same `build/libs`
CAUSE: Established: `gradlew runServer` **repacks `build/libs/*.jar`** as a side effect (incremental → MIXED). The historical order build → verify → smoke → deploy verified the *pre-smoke* jar and shipped the *post-smoke* repack; the hash changed across the smoke ste...
FIX: Binding corrected ritual: build → wide **two-direction** `javap` (sample must include untouched-since-M02 classes like `AudioManagerClient`, checking BOTH `func_` presence AND `getMinecraft`/`getTileEntity`/`getWorld` absence) → record hash → deploy with **no ...
FAILED: - A "small javap sample" as the reobf pass/fail gate. - The order build → verify → smoke → deploy (verifies pre-smoke jar, ships post-smoke repack).
VERIFY: RUNTIME_VERIFIED for the incident (batch-8 `C181...` crashed the same way as M04; hash change proven across smoke) and BUILD_VERIFIED for the correction (deployed `EF93...` verifie...
### BUILD-004 - `runServer` / `runClient` rewrite `build/libs` UNMAPPED (reobf must be the last step)
MOD: Refined Storage (TREE B, 1.11.2 → 1.8.9); corroborated by Thermal Expansion, DartCraft, IC2 Classic
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: Yes for FG 2.1 1.8.9 ports that run dev smoke before deploying.
CAUSE: Established: "FG 2.1 run tasks rewrite build/libs unmapped" (the dev run tasks regenerate/repack the jar output): "`runClient` (like `runServer`) rewrites build/libs UNMAPPED".
FIX: Iron gate (Refined Storage TREE B, binding): "clean + build, EXPLICIT reobfJar, boot test, EXPLICIT reobfJar AGAIN (runServer AND runClient rewrite the jar unmapped), byte-scan twice (both 0) + javap mapped-call-present, deploy with NO gradle task in between, ...
FAILED: Verifying reobf *before* the run and deploying *after* (the run silently unmapped the jar in between).
VERIFY: RUNTIME_VERIFIED / BUILD_VERIFIED — proven by byte-scan (2 hits) immediately after a green boot on a proven-mapped jar; corrected gate confirmed the redeploy at 0 hits twice.
### BUILD-005 - `javap` "`func_` present" is insufficient; the correct gate is MCP-name ABSENCE
MOD: Refined Storage (TREE B); corroborated by BuildCraft, extrautilities
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: Yes — general reobf-verification principle for FG 2.1 1.8.9 mods.
CAUSE: Established: a mod class that *overrides* a vanilla method gets the SRG name in bytecode regardless of whether the class's constant-pool references were remapped. So `func_` presence is not evidence of a fully mapped jar.
FIX: Gate on **MCP-name ABSENCE**: scan for `setCreativeTab`/`setHardness`/`setResistance`/`setLightLevel`/ `setStepSound` = 0 hits across probe classes, **plus** require the mapped call to be PRESENT (`func_77637_a`). "a 0 without a present-mapped-call is rejected...
FAILED: Checking `func_` presence only (done twice, once per tree/slice).
VERIFY: RUNTIME_VERIFIED (crash) + BUILD_VERIFIED (corrected gate: `ItemBase` calls `func_77637_a`, 0 hits on 5 probe classes).
### BUILD-006 - False-clean verification: single byte-scan transient reads / `javap` failures score 0
MOD: Refined Storage (TREE B)
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: The principle (never trust one scan; pair negative + positive evidence) is general. The
CAUSE: Established for the two mechanisms: (a) a transient/racy file read yields a spurious 0; (b) PowerShell `Measure-Object` on empty/failed `javap` output counts 0 matches, which is indistinguishable from a true-clean scan.
FIX: Scan TWICE (both must be 0) **plus** a `javap` that must show the mapped call PRESENT (`func_77637_a`); "a 0 without a present-mapped-call is rejected as inconclusive."
FAILED: - Trusting a single byte-scan. - Treating a `javap` count of 0 (from failure/empty output) as "clean".
VERIFY: RUNTIME_VERIFIED (masked unmapped deploy; subsequent two-scan gate confirmed 0 hits twice).
### BUILD-007 - FG 2.1 does not reliably re-sync `src` → `build/sources`; delete stale build dirs first
MOD: Refined Storage (TREE B)
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: Yes for FG 2.1 1.8.9 ports.
CAUSE: Established as toolchain behaviour: "FG 2.1 does not reliably re-sync src→build/sources".
FIX: "always delete `build/sources`+`build/classes` before `compileJava` (`build/tmp` preserved)." (Note: delete the specific build subdirectories, not `gradlew clean` — see BUILD-008.)
FAILED: Relying on incremental `compileJava` after source edits.
VERIFY: BUILD_VERIFIED — repeated in PORTING_LOG failure-mode lists for Slice 1 and Slice 2 (and mirrored by DartCraft's stale-packaging rule, BUILD-009).
### BUILD-008 - Clean-build discipline: never bare `gradlew clean` (it destroys reusable decompiled MC sources)
MOD: ActuallyAdditions (contract shared by Thermal Expansion, BuildCraft, IC2 Classic, Friendly Chests, AE1)
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: Yes — the rule is stated independently by many ports.
CAUSE: Established: `clean` wipes the generated/decompiled MC workspace; offline builds depend on those sources already being present.
FIX: Never `gradlew clean`. Instead delete only the stale output subdirectories (`build/classes`, `build/libs`, `build/resources`, or `build/sources`+`build/classes`) before rebuilding. Friendly Chests states the house rule: "never run bare `clean` (would nuke `bui...
FAILED: Running `gradlew clean` to force a rebuild (many ports forbid it).
VERIFY: VERIFIED (as an environment rule) — repeated documented rule; the alternative (deleting specific build subdirs) is what the reobf-fix workflows actually use.
### BUILD-009 - Stale incremental packaging ships a jar missing assets; `clean build` + `jar tf` verification
MOD: DartCraft (1.5.2 → 1.8.9)
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: Yes — same class as the extrautilities "stale incremental jar shipping missing assets".
CAUSE: Established: `processResources` reports UP-TO-DATE while the reobf step repacks the jar, so new resources never land in the shipped jar.
FIX: "ALWAYS `clean build` … and confirm with `jar tf build\libs\*.jar | Select-String <asset>` before deploying or blaming bindings." (Workaround for the reobf-side variant: an explicit reobf pass, BUILD-002.)
FAILED: Blaming model bindings for missing assets without inspecting the jar contents; trusting incremental packaging.
VERIFY: RUNTIME_VERIFIED (missingno in client) + BUILD_VERIFIED (clean build; assets verified in jar by `jar tf` grep).
### BUILD-010 - Reobfuscation does not remap inherited MC calls whose `invokevirtual` owner is the mod class
MOD: BuildCraft (3.7.4, 1.5.2 → 1.8.9); same class of bug in AE1 (`getWorld` → `func_145831_w` `AbstractMethodError`)
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: Yes — general ForgeGradle 2.1 reobf limitation.
CAUSE: Established: "ForgeGradle's reobfuscation does not remap that call because the owner is not a Minecraft class."
FIX: "call inherited Minecraft methods through `super` or a Minecraft-typed reference, and verify every production jar with `javap`." Workaround note: AE1's interface re-declaring a vanilla-inherited method (`getWorld` → `func_145831_w`) threw `AbstractMethodError`...
FAILED: Calling inherited MC methods directly on `this` inside mod subclasses; assuming `reobfJar` success means all inherited calls were remapped.
VERIFY: RUNTIME_VERIFIED (client crash `NoSuchMethodError ItemBuildCraft.setCreativeTab`; AE1 `AbstractMethodError`) + BUILD_VERIFIED (fixed jar `javap` shows `super.setCreativeTab` → `Ite...
### BUILD-011 - Deploy-before-smoke ordering + hash-match + no Gradle between verify and copy
MOD: Baubles / Refined Storage / Thermal Expansion / IC2 Classic / DartCraft / ActuallyAdditions (shared ritual)
ORIG: 1.12.2 / 1.11.2 / 1.10.2 / 1.5.2 / 1.7.10 / 1.11.2 | TARGET: 1.8.9
UNIV: Yes — the single most repeated deployment discipline across the audit set.
CAUSE: Established: `runServer`/`runClient` repack the output jar; the verify and the copy must act on the same artifact.
FIX: 
FAILED: Copy-after-smoke; running any Gradle task between verifying the hash and copying to Prism; deploying without recording/verifying the hash on both sides.
VERIFY: VERIFIED / RUNTIME_VERIFIED — applied every deploy; hashes recorded and Prism copies confirmed; the ordering itself is a proven response to the repack incidents.
### BUILD-012 - Offline dependency resolution: `file://` local Maven mirror + `--offline` (dead/http hosts; Gradle 2.7 cache metadata)
MOD: Mekanism (1.7.10 → 1.8.9); reused by LP/BC/AE1 forks via `local-maven/`
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: Yes — offline 1.8.9 builds on this machine.
CAUSE: Established: the dependency repositories are dead or http-only; the local Gradle cache metadata was written by a newer Gradle and is not usable by the Gradle 2.7 wrapper in `--offline` mode.
FIX: Add a `file://` Maven repository `PORTING/localrepo` (containing MCMultiPart 1.0.9_47 and JEI 2.28.18.186, pom+jar) as the FIRST repository in `build.gradle`, and build with `--offline`. Reused concept `local-maven/` mirror in the LP/AE1 ports.
FAILED: Attempting to use the existing (newer-Gradle) cache directly; relying on the dead/modern repositories.
VERIFY: BUILD_VERIFIED — "`gradlew compileJava --offline` resolves and compiles"; BUILD_AND_DEPLOY confirms "`--offline` against the local Gradle cache + `..\PORTING\localrepo`".
### BUILD-013 - ForgeGradle 2.1 `api` source set isolation (cannot see `src/main/java`; output not runtime/shipped)
MOD: Mekanism
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: Yes for FG 2.1 mods that shade a shared API (`cofh.api.*`) required at runtime.
CAUSE: Established from FG bytecode: `api.compileClasspath = apiCompile + forgeGradleMc + forgeGradleMcDeps + provided`; `main.compileClasspath = main.compileClasspath + api.output`; run tasks use `configurations.runtime`. So `api` output (a) cannot resolve `main` cl...
FIX: New dedicated source set `cofhapi` (`src/cofh/java`) visible to both `api` and `main` compile classpaths and added to `main.runtimeClasspath`, packed into `jar`: ``` sourceSets { cofhapi { java { srcDir 'src/cofh/java' } } } sourceSets.api.compileClasspath += ...
FAILED: Putting the cofh API in `src/main/java` (breaks the `api` compile against MC-only) or moving it into the `api` source set (not shipped / not on runtime classpath).
VERIFY: BUILD_VERIFIED + RUNTIME_VERIFIED — dedicated server "loads past all `TileEntity*`/`IEnergyWrapper` loads (no `NoClassDefFoundError`)".
### BUILD-014 - UTF-8 source encoding (javac defaulted to Cp1252 → unmappable-character errors)
MOD: Mekanism
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: Yes on Windows/other non-UTF-8 default locales.
CAUSE: Established: javac's platform-default charset on this Windows machine is Cp1252.
FIX: Set `tasks.withType(JavaCompile) { options.encoding = 'UTF-8' }`.
FAILED: None documented.
VERIFY: BUILD_VERIFIED — "build log clean; `CTM.class` produced."
### BUILD-015 - No annotation processor on Gradle 2.7; CleanMix rejects classic refmaps → SRG-direct refmap-less mixins
MOD: Offhand backport (1.9 mechanic → 1.8.9 via Mixin)
ORIG: 1.9 (feature source) | TARGET: 1.8.9
UNIV: Yes for Mixin-on-FG-2.1/Gradle-2.7 1.8.9 projects (no annotation processor).
CAUSE: Established: "No annotation processor on Gradle 2.7, and CleanMix 0.7.2 rejects classic-format refmaps"; CleanMix uses a mixin-keyed refmap format (`mappings: {mixin/path: {...}}`), proven by extracting its own jar's refmap.
FIX: "refmap deleted entirely; mixin is now SRG-direct + refmap-less — `@Inject method="func_..."` strings, `@Accessor("field_70458_d", remap=false)` instead of `@Shadow`, `remap=false` everywhere." (Workaround, documented as such, driven by the CleanMix format mis...
FAILED: - Hand-writing a `mixins.offhand.refmap.json` in the classic owner-keyed format. - `@Shadow` declarations expecting a refmap entry (without a working refmap, `@Shadow` fa...
VERIFY: RUNTIME_VERIFIED — rebuilt jar with no refmap in jar, all 6 SRG strings present; boot log `Preparing mixins.offhand.json (1)` with NO refmap error and `APPLY ... -> InventoryPlayer...
### BUILD-016 - Jar SHA256 evidence and deploy receipts (both-sides hash match)
MOD: Mekanism / Refined Storage / baubles / Thermal Expansion / extrautilities (all)
ORIG: varied | TARGET: 1.8.9
UNIV: Yes.
CAUSE: Established (workflow): Gradle run tasks repack the jar and multiple builds supersede each other, so jar identity must be pinned by hash at both ends.
FIX: Record the full SHA-256 of the built jar and the Prism copy, assert equality, and (for doubtful reports) confirm the deployed size/hash before diagnosing. Mekanism lists a table of SHA-256 per shippable jar and keeps the superseded list explicit; Refined Stora...
FAILED: Recording only a truncated build hash; listing superseded hashes without marking the current one (Refined Storage headers, Mekanism "Deploy receipt" previous-pass hashes)...
VERIFY: VERIFIED — hashes recorded and Prism copies confirmed across every audited port (e.g. baubles `SHA256 … Prism copy hash identical`; Mekanism deploy-receipt table).
### BUILD-017 - Dev-environment log noise is expected and must be classified, not treated as build failures
MOD: JEI (1.10.2 → 1.8.9); corroborated by IC2 Classic, BuildCraft, ActuallyAdditions, Thermal Expansion
ORIG: 1.10.2 | TARGET: 1.8.9
UNIV: Yes for the 1.8.9 Offline ForgeGradle dev environment.
CAUSE: Established (by observation): FML dev-environment binary-patch/signature and console-appender setup, plus the offline Forge version check, produce these logs in every 1.8.9 FG dev run.
FIX: Whitelist/exclude the known dev-env noise in the smoke harness ("whitelists dev-env noise"); audit only for unexplained errors. IC2: "dev-env lines (binary patches/signature) are noise". BuildCraft: "FML binary-patch ERROR lines in the dev log are 'harmless an...
FAILED: Treating these lines as failures in smoke/log audits (early smoke FAILs were traced to exit-code/log checks; harness noise had to be excluded by prefix).
VERIFY: VERIFIED (as classified noise) — "These recur in all 1.8.9 ForgeGradle dev runs (also present in Phase 0 `runServer.log`/`runClient.log`)". Smoke harnesses explicitly whitelist the...
### BUILD-018 - Access-transformer re-derivation when MCP mappings change (snapshot → `stable_22`)
MOD: JEI (1.10.2 → 1.8.9)
ORIG: 1.10.2 | TARGET: 1.8.9
UNIV: Yes whenever a source AT is ported to a different MCP mapping set.
CAUSE: Established: AT entries reference SRG names that changed between mapping sets; `RenderItem.renderModel` also moved packages (`renderer` → `renderer.entity`).
FIX: Re-derive the AT mechanically: "AT re-derived (4 entries verbatim, 2 RenderItem entries repathed to renderer/entity, SRG confirmed via joined.srg)". Key facts recorded: only 2 of 6 documented AT method entries change class; 4 field entries verbatim.
FAILED: Reusing the source AT verbatim (would reference stale SRG ids / wrong class).
VERIFY: BUILD_VERIFIED — AT re-derived and "SRG confirmed via joined.srg" before the compile gate.
### BUILD-019 - Deploy-target path/instance discipline (wrong folder / wrong Prism instance)
MOD: ActuallyAdditions (wrong `modsmods` folder); DartCraft (wrong Prism instance)
ORIG: 1.11.2 / 1.5.2 | TARGET: 1.8.9
UNIV: Yes (deployment hygiene).
CAUSE: Established: a literal folder name from a brief was used without checking Prism's actual mods path; and multiple same-name Prism instances exist (DartCraft `1.8.9`, `1.8.9(1)`, `1.8.9(2)`, `1.8.9(3)`).
FIX: Use the single, verified deploy target per port (e.g. AA: `...\PrismLauncher\instances\1.8.9(1)\minecraft\mods -- the ONLY deploy target`; DartCraft: `...\instances\1.8.9(2)\minecraft\mods`, and "Do NOT use `1.8.9`, `1.8.9(1)`, or `1.8.9(3)`"). Verify the Pris...
FAILED: Trusting a brief's literal path; assuming any similarly-named instance is the test instance.
VERIFY: RUNTIME_VERIFIED (mod appeared absent because Prism never loaded `modsmods`) and corrected by using the verified target.
### BUILD-020 - Stale deployed jar / deployed-artifact identity uncertainty
MOD: Thermal Expansion (1.5.2 → 1.8.9); Refined Storage TREE B
ORIG: 1.5.2 / 1.11.2 | TARGET: 1.8.9
UNIV: Yes.
CAUSE: Established (workflow): a build/deploy mismatch (repack or missed re-copy) ships a jar that is not the one just verified; without hash/size confirmation a subsequent report cannot be trusted.
FIX: Re-deploy the freshly verified jar; require the user to confirm the deployed size/hash (RS: confirm the `1,572,134` size) before treating a report as current. Prevent it via the deploy-before-smoke ritual (BUILD-011) and hash receipts (BUILD-016).
FAILED: Diagnosing a "still broken" report as a code bug without first confirming the deployed jar identity (this wasted a diagnostic round in Refined Storage).
VERIFY: RUNTIME_VERIFIED (a user "still broken" report traced to a stale deploy) / UNVERIFIED for the specific RS drive-disk visibility question (never confirmed).
### BUILD-021 - Windows/PowerShell toolchain-scripting pitfalls (case-insensitive compares, substring replaces, Copy-Item, dead interpreters)
MOD: Refined Storage (TREE A + B); corroborated by Thermal Expansion, DartCraft, ActuallyAdditions
ORIG: 1.9.4 / 1.11.2 | TARGET: 1.8.9
UNIV: The categories are general; exact commands are Windows/PowerShell-specific.
CAUSE: Established: Windows/PowerShell default semantics (case-insensitive `-eq`; greedy literal `String.Replace`; backslash/quote handling; wildcard rejection; case-insensitive filesystem) and a broken interpreter shim.
FIX: 
FAILED: Using `-eq` for case detection; global `String.Replace` without token boundaries; `Copy-Item` into a missing directory; relying on `python3`; expecting `git status` to sh...
VERIFY: VERIFIED (workflow) — each pitfall caused a documented failure that was repaired; the corrected commands are recorded in the logs.
### BUILD-022 - Mapping choice and decompile pipeline (`stable_22`; `joined.srg` + CSVs → SpecialSource → Vineflower)
MOD: brainstorming (vanilla 1.8.9 reconstruction framework); AppliedEnergistics uses the same mapping facts
ORIG: 1.8.9 (target itself) | TARGET: 1.8.9
UNIV: Yes for 1.8.9 tooling.
CAUSE: Not a defect; a design choice. The docs state: MCP `stable_22` "matches the 1.8.9 modding ecosystem", and the decompile pipeline is `joined.srg` + `stable_22` CSVs → `joined-mcp.srg` → SpecialSource remap → Vineflower decompile.
FIX: Use `stable_22` mappings (consistent with every other port) and the documented pipeline for building deobfuscated sources.
FAILED: None documented as a failed attempt (the danger noted is the secondary Forge-patched source tree: "partially mapped (376 `func_`, 292 `field_`), not buildable" — a reusab...
VERIFY: UNVERIFIED (as stated for the pipeline detail) — the audit notes the second source tree is Forge-patched and not buildable; the pipeline is described, not independently reproduced ...

########## FILE: 02_models_blockstates_textures.md ##########
### MODEL-001 - A JSON model may not declare both `parent` and `elements`
MOD: BuildCraft (1.5.2→1.8.9); IC2 Classic (1.7.10→1.8.9); Thermal Expansion (1.5.2/1.11.2→1.8.9); IC2C port (1.10.2→1.8.9)
ORIG: mixed (1.5.2, 1.7.10, 1.10.2, 1.11.2) | TARGET: 1.8.9
UNIV: yes — engine rule for any 1.8.9 asset pack.
CAUSE: 1.8.9's `ModelBlock.Deserializer` enforces that a model has *either* `elements` *or* `parent`; supplying both throws `JsonParseException: BlockModel requires either elements or parent, found both`. This is an engine-level parser rule, confirmed independently b...
FIX: Give each model file a single role: - geometry models: `elements` only (no `parent`); - variant/texture children: `parent` only (no `elements`). Split a combined model into a base geometry model plus children that only reference `parent`. IC2's rule: "sub-cube...
FAILED: - Copying a 1.5.2/1.7.10/1.9-era model verbatim that combined a parent texture set with local `elements` (documented as recurring across BuildCraft slices 7, 9f, 10, 11, ...
VERIFY: VERIFIED — the failure is a deterministic parser rejection documented as observed and fixed in independent ports (BuildCraft, Thermal Expansion, IC2 Classic/IC2C). No compile succe...
### MODEL-002 - Flat item models must parent `builtin/generated` (`item/generated` does not exist)
MOD: Actually Additions (1.11.2→1.8.9 proxy); Applied Energistics 1 (1.5.2→1.8.9); OpenBlocks (1.12.2→1.8.9); Refined Storage (1.11.2→1...
ORIG: mixed (1.5.2, 1.7.10, 1.11.2, 1.12.2) | TARGET: 1.8.9
UNIV: yes for any 1.8.9 mod porting flat items from 1.9+.
CAUSE: 1.8.9 vanilla ships 515 item JSONs but **no** `generated` / `handheld` parent files. The later-version parents (`item/generated`, `item/handheld`) do not exist in the 1.8.9 client jar. The documented, recurring mistake is carrying the 1.9+/1.12.2 parent name i...
FIX: Use `"parent": "builtin/generated"` for flat items. Because `builtin/generated` does **not** carry implicit hand transforms on 1.8.9, also add an explicit `display` block (see MODEL-018).
FAILED: - `"parent": "item/generated"` (OpenBlocks glider/AA hoe; thermal; AE1). - `"parent": "item/handheld"` (Actually Additions item, per OpenBlocks §M). - Concluding the regi...
VERIFY: VERIFIED — OpenBlocks records user confirmation "TPP identical to 1.12.2 on 2026-09-12"; AE1 records "Client fix 1"; Thermal `S6-F1-1`. The 515-JSON observation is a direct file li...
### MODEL-003 - `block/block` parent does not exist; use `block/cube`
MOD: OpenBlocks (1.12.2→1.8.9); IC2 Classic (1.7.10→1.8.9); Actually Additions (1.11.2→1.8.9 proxy)
ORIG: 1.7.10, 1.11.2, 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 assets.
CAUSE: `models/block/block.json` does not exist in the 1.8.9 vanilla jar. The 1.8.9 equivalent base cube model is `block/cube`. (Bare `cube` is also not a valid 1.8.9 parent name — IC2.)
FIX: Use `"parent": "block/cube"` for a standard cube. When adding explicit `display` transforms, copy them from the vanilla `block/cube` model (BuildCraft reuses "verbatim vanilla block-item `display`").
FAILED: - `"parent": "block/block"` (OpenBlocks Auto Anvil; BuildCraft model fix list; Thermal Copy A trim art referencing `block/block`). - Bare `"parent": "cube"` (IC2 modern-p...
VERIFY: VERIFIED — documented across three independent ports as observed failures and fixes; IC2 `RENDERING_NOTES.md` #6 explicitly lists `block/block` among names that "do not exist".
### MODEL-004 - Sub-cube item models are elements-only (no parent)
MOD: IC2 Classic (1.7.10→1.8.9); IC2C port (1.10.2→1.8.9)
ORIG: 1.7.10 / 1.10.2 | TARGET: 1.8.9
UNIV: pattern applies to any 1.8.9 mod with custom 3D item geometry.
CAUSE: Sub-cube item geometry plus a parent is the banned combination (MODEL-001). 1.8.9 item models that draw a full cube from JSON must either be elements-only or use a single legal parent.
FIX: Build 3D item models as elements-only (no `parent`). Add an explicit `display` block (see MODEL-018), since a 3D ItemBlock cube otherwise gets identity transforms and renders full-size in hand (IC2 `RENDERING_MIGRATION.md` §Post-deploy fix).
FAILED: None documented beyond the general parent+elements mistake.
VERIFY: VERIFIED — IC2 lists it as a repeated solution; corroborated by the parent+elements ban.
### MODEL-005 - Blockstate `"model"` refs are relative to `models/block/` (double `block/` bug)
MOD: Applied Energistics 1 (1.5.2→1.8.9); BuildCraft (1.5.2→1.8.9); Actually Additions (1.11.2→1.8.9 proxy)
ORIG: 1.5.2, 1.11.2 | TARGET: 1.8.9
UNIV: yes — Forge 1.8.9 blockstate convention.
CAUSE: `ForgeBlockStateV1.Variant.Deserializer#getBlockLocation` automatically prepends `block/` to a blockstate `"model"` value, which is therefore interpreted relative to `models/block/`. Writing the `block/` segment explicitly yields `models/block/block/foo.json`.
FIX: Write the model path relative to `models/block/`: `"model": "modid:controller"`. By contrast, a model's `"parent"` is a full path (`"parent": "block/cube"`), and item models resolve via `ModelBakery` to `models/item/<name>.json`.
FAILED: - `"model": "appliedenergistics:block/controller"` (AE1 Slice 3a fix 2(a)/(b)). - Factory blockstate double `block/` (BuildCraft slice 12).
VERIFY: VERIFIED — AE1 records the observed doubled-prefix bug and fix; BuildCraft records the same in the slice-12 passes. The mechanism is named down to the Forge method.
### MODEL-006 - Enumerate every variant combination in the blockstate file
MOD: OpenBlocks (1.12.2→1.8.9)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: yes — blockstate ↔ model mapping is core 1.8.9 behaviour.
CAUSE: 1.8.9 selects the model by (blockstate location + property values). If the blockstate JSON omits a combination, no model is baked for it.
FIX: "Blockstate must enumerate facing × powered (8)" for the XP Shower. Enumerate the full cross-product of active properties (or add a `default`/catch-all variant where supported by the format).
FAILED: None documented beyond the initial incomplete file.
VERIFY: VERIFIED — OpenBlocks records the fix (fix loop 1) and the port user-confirmed the feature.
### MODEL-007 - The model bake is keyed by blockstate location, not model location
MOD: IC2 Classic (1.7.10→1.8.9); IC2C port (1.10.2→1.8.9)
ORIG: 1.7.10 / 1.10.2 | TARGET: 1.8.9
UNIV: pattern for any 1.8.9 dynamic/baked model work.
CAUSE: Forge 1.8.9's `ModelBakeEvent` exposes a model registry keyed by `ModelResourceLocation` where the block's location carries the state; the bake key is the blockstate location, not the model file location. A wrong registry name (e.g. `"cable"` vs `"cableBlock"`...
FIX: Install/replace dynamic models against the correct `ModelResourceLocation` (blockstate-keyed). For state-dependent geometry on 1.8.9, use Forge `ISmartBlockModel` + `getExtendedState` (`ibakedmodel` has no state argument), as in the cable→baked migration.
FAILED: - Keying the bake installer on a model name rather than the blockstate location/MRL. - Using the wrong registry name string (`"cable"` vs `"cableBlock"`) in the installer...
VERIFY: VERIFIED — IC2 records the wrong-key regression and fix; the interface fact is documented as confirmed in Forge sources.
### MODEL-008 - Non-standard registry names need a client `IStateMapper` to reach the clean asset domain
MOD: BuildCraft (1.5.2→1.8.9); LP (BuildCraft-derived, planned); IC2 Classic (client state mapper)
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: general Forge 1.8.9 technique.
CAUSE: The registry name determines the default `ModelResourceLocation`. When the registry name is not a plain `modid:name`, the default asset path is wrong; a client `IStateMapper` must map the block state to the intended asset resource location. Separately, a state...
FIX: Register an `IStateMapper` (`ModelLoader.setCustomStateMapper`, exists on 1.8.9) that maps the block to the clean `buildcraft` asset domain, preserving all orientation properties. LP's delta reuses "metadata→properties + `IStateMapper`" as a repeated solution.
FAILED: - Relying on the default mapper for module-prefixed registry names. - A state mapper that omitted a property (engine `facing`, then quarry/mining-well `facing`).
VERIFY: VERIFIED — BuildCraft records the mapper for engines/tank/pump/refinery/laser/silicon/quarry and the facing-forwarding regressions; Mekanism `IStateMapper` facts are corroborated b...
### MODEL-009 - `ModelResourceLocation` / `IStateMapper` are client-only and must not be touched server-side
MOD: Mekanism (1.7.10→1.8.9); IC2C port (1.10.2→1.8.9)
ORIG: 1.7.10 / 1.10.2 | TARGET: 1.8.9
UNIV: critical for any 1.8.9 mod with server + client halves.
CAUSE: `IStateMapper` and `ModelResourceLocation` are `@SideOnly(CLIENT)`. FML `SideTransformer` strips such classes/members on the dedicated server. `@ObjectHolder` classes are force-loaded by `ObjectHolderRegistry.findObjectHolders` via `Class.forName(name, true, c...
FIX: Move client-only state-mapper/model code into `ClientProxy`/client-only methods, e.g. Mekanism FIX-1 ("moved mapper registration to `ClientProxy`/`GeneratorsClientProxy.registerBlockRenders()`") and FIX-2 ("moved `ModelResourceLocation` fields + `getWalkieTalk...
FAILED: - Keeping `IStateMapper` registration in common `@ObjectHolder`/item classes (Mekanism P0-1). - Keeping `ModelResourceLocation` fields in common item classes (Mekanism P0...
VERIFY: VERIFIED — Mekanism's crash reports show the exact `NoClassDefFoundError`; the fix is recorded and the class-load path is quoted from `API_DELTA.md`. IC2C corroborates.
### MODEL-010 - `missingno` from resource path / asset-domain / case mismatch
MOD: Extra Utilities (1.12.2→1.8.9); Mekanism (1.7.10→1.8.9); Refined Storage (1.11.2→1.8.9); IC2 Classic
ORIG: 1.7.10 / 1.11.2 / 1.12.2 | TARGET: 1.8.9
UNIV: yes for any 1.8.9 port on Windows (case-insensitive FS hides the bug locally but jars are
CAUSE: Resource lookup in jars/zips is **case-sensitive**. The mod id is lowercased (`GameData.addPrefix`) and the asset domain must match (`assets/<lowercased modid>/`). Files named with different case (`Teleporter.png` vs the referenced lowercase name) are not foun...
FIX: - Rename the asset tree to the lowercased mod id and rebuild ("moved to `assets/extrautilities/`"). - Keep texture filenames/CTM names lowercase and check them with an asset linter. - Point item JSONs at real texture FILEs, not stitched sprite names. - For mis...
FAILED: - Shipping assets under a folder whose name differs only by case/domain (Extra Utilities `assets/extrautils/` ≠ modid `extrautilities`, EU M01; Mekanism CTM renames with ...
VERIFY: VERIFIED — Extra Utilities records the asset-domain fix; Mekanism built an `asset-lint.ps1` that reports "0 missing (372 JSON files)"; IC2 records the sprite-name rule.
### MODEL-011 - Blocks and items share one stitched atlas; non-JSON-referenced textures must be stitched explicitly
MOD: Applied Energistics 1 (1.5.2→1.8.9); OpenBlocks (1.12.2→1.8.9); IC2 Classic; Thermal Expansion
ORIG: 1.5.2, 1.7.10, 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9.
CAUSE: 1.8.9 stitches blocks and items into a **single** atlas (`getTextureType()` is gone). The stitcher walks textures referenced by JSON models/blockstates; textures added only via a lazily-baked model or a runtime/`IconRegister`-style path bypass that walk and ar...
FIX: Register non-JSON-referenced textures on `TextureStitchEvent.Pre` (`TextureMap.registerSprite`). The OpenBlocks "STANDING LESSON" is explicit: "Explicit `TextureStitchEvent.Pre` for lazily-baked models". Thermal notes the single-atlas/fires-once fact.
FAILED: - Assuming `IIcon`/`registerBlockIcons`/`getIcon` still drives stitching (they were replaced by JSON models; only JSON-referenced textures get stitched). - Expecting lazi...
VERIFY: VERIFIED — OpenBlocks records the hopper fix ("Stitch lazily-baked sprites at `TextureStitchEvent.Pre`") and labels it a standing lesson; AE1 registers non-JSON textures on `Textur...
### MODEL-012 - The block atlas rejects non-square / format-invalid textures
MOD: BuildCraft (1.5.2→1.8.9); DartCraft (1.5.2→1.8.9); Thermal Expansion (1.5.2→1.8.9); Extra Utilities (1.12.2→1.8.9)
ORIG: 1.5.2, 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 asset packs.
CAUSE: The 1.8.9 block atlas requires square sprites unless the texture is declared as an animation via `.png.mcmeta`. 64×32 model sheets, 18×87 sprites, etc., fail. Power-of-two square is expected.
FIX: - Rescale/pad to a square texture. BuildCraft used "nearest-neighbour row duplication of 64×32 sheets to 64×64" so existing UVs stay valid. - Split non-square art into a square atlas copy + a `particle` crop (Thermal `make_engine_atlas.ps1`). - Or ship `.png.m...
FAILED: - Shipping 64×32 sheets (BuildCraft engines slice 7, hopper sheets slice 12). - `rwtemaBlade.png` (18×87) in Extra Utilities (fails the square-sprite stitch). - Non-squar...
VERIFY: VERIFIED — BuildCraft explicitly reports the stitcher error and the 64×64 rescale; DartCraft and EU independently document the same rejection.
### MODEL-013 - Multi-frame animated textures require `.png.mcmeta` (`{"animation":{}}`)
MOD: Thermal Expansion (1.5.2→1.8.9)
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9.
CAUSE: The 1.8.9 stitcher treats a non-square texture as invalid unless it is announced as an animation. The port's fix: ship `.png.mcmeta` containing `{"animation":{}}` next to the strip.
FIX: Add the `.png.mcmeta` sidecar with `{"animation":{}}` for every multi-frame strip.
FAILED: None documented beyond omitting the `.mcmeta`; the mistake recurred three times (energy-cell liquid `S2-F1-3`, engine atlas `S3-F1-1`, buckets `S6-F2-2`).
VERIFY: VERIFIED — Thermal records the error and fix across three separate strips.
### MODEL-014 - Registering the same texture file twice orphans the first sprite
MOD: Thermal Expansion (1.5.2→1.8.9)
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 Forge.
CAUSE: `TextureMap.registerSprite` caches by the location **string** but looks up by the location **object**: registering the same file twice via distinct `ResourceLocation` objects orphans the first sprite (its UVs become zero-area). (Documented for 1.8.9 Forge.)
FIX: Register each texture file once; share one sprite object between keys that resolve to the same file. Optionally resolve sprites from the owning object (e.g. Forge `Fluid.getStill()`) rather than by icon name.
FAILED: - Registering a sprite both via a JSON model reference and again on `TextureStitchEvent.Pre`. - Registering a sprite twice under different `ResourceLocation` object insta...
VERIFY: VERIFIED — Thermal records the failure (`CF2-9`) and the guard in `RENDERING.md`.
### MODEL-015 - Forge fluid/custom blockstates silently ignore `custom` without `"forge_marker": 1`
MOD: Thermal Expansion (1.5.2→1.8.9)
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 Forge fluid/custom blockstates.
CAUSE: The vanilla blockstate parser drops the `custom` object unless the file opts into Forge's extended format with `"forge_marker": 1` at the top level. Without it, the `custom` fluid index/colour data is discarded and the default fluid is used.
FIX: Add `"forge_marker": 1` to any blockstate that uses Forge `custom` data (e.g. fluid-variant blockstates), so Forge's `ForgeBlockStateV1` deserializer consumes `custom`.
FAILED: None documented beyond omitting `forge_marker`.
VERIFY: VERIFIED — Thermal records "every fluid loaded as water" and the fix (`S6-F1-3`).
### MODEL-016 - Asset lint: registered blocks/items/variants → blockstate+model+texture+lang exist
MOD: Actually Additions (1.11.2→1.8.9 proxy); Mekanism (1.7.10→1.8.9); Refined Storage (1.11.2→1.8.9)
ORIG: 1.7.10 / 1.11.2 | TARGET: 1.8.9
UNIV: yes — recommended pre-deploy gate for any 1.8.9 port.
CAUSE: The registry→asset graph is large; a registered block/item/variant can silently lack a blockstate, model, texture or lang entry.
FIX: Run an automated asset linter that walks registered blocks/items/variants and asserts a blockstate+model+texture+lang entry exists for each. Implementations: - Actually Additions: `tools/asset-lint.py` — baseline "0 error(s), 0 warning(s)", 93 orphan textures;...
FAILED: - Spot-checking assets by eye instead of a full sweep (IC2's lesson: "84/84 rule, not spot-checks").
VERIFY: VERIFIED — AA and Mekanism both ran it and reported clean counts; the counts are doc/evidence-file claims.
### MODEL-017 - `.lang` files are keyed by exact (case-sensitive) UPPERCASE locale filename
MOD: Baubles (1.12.2→1.8.9)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 resource packs.
CAUSE: 1.8.9 keys mod `.lang` files by the EXACT (case-sensitive) locale filename and looks up using the UPPERCASE locale code (`en_US`). The port had copied the 1.12+ lowercase convention.
FIX: Rename locale files to uppercase region: all 23 files renamed to `en_US`, `de_DE`, `zh_CN`, etc. (Ties to `pack.mcmeta` `pack_format` 1 for 1.8.9 vs 3 for 1.12.)
FAILED: - Shipping `en_us.lang` (lowercase region) copied from 1.12+ conventions.
VERIFY: VERIFIED — Baubles records the fix after keying by exact filename; the file-rename is described as applied to all 23 files.
### MODEL-018 - Item held/inventory transforms: explicit `display` required; absent `display` = identity
MOD: Applied Energistics 1 (1.5.2→1.8.9); OpenBlocks (1.12.2→1.8.9); Refined Storage (1.11.2→1.8.9); Extra Utilities (1.12.2→1.8.9); IC...
ORIG: mixed (1.5.2, 1.7.10, 1.11.2, 1.12.2) | TARGET: 1.8.9
UNIV: yes for 1.8.9 items.
CAUSE: 1.8.9's `builtin/generated` does **not** carry the implicit hand transforms that 1.9's `item/generated` carries. Vanilla flat items therefore ship an explicit `display` block. 3D ItemBlock cubes without `display` render full-size in hand. Additionally, `ForgeH...
FIX: Copy the vanilla flat-item `display` block verbatim. The canonical 1.8.9 numbers (from `assets/minecraft/models/item/iron_ingot.json`, also cited for `redstone`/`paper`/`diamond`): - `thirdperson`: rotation `[-90,0,0]`, translation `[0,1,-3]`, scale `0.55`; - ...
FAILED: - Omitting `display` (AE1; DartCraft; Refined Storage's 54 disk models; Thermal; BuildCraft). - Copying 1.12.2 display numbers literally — 1.12.2 wraps every transform in...
VERIFY: VERIFIED — multiple ports record user-confirmed in-game held/inventory appearance (OpenBlocks glider "TPP CONFIRMED identical"; Refined Storage M01 user-reported; IC2 post-deploy f...
### MODEL-019 - JSON item model scalar `"scale"` must be a JsonArray
MOD: Thermal Expansion (1.5.2→1.8.9)
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 JSON.
CAUSE: 1.8.9's model parser requires `display.<perspective>.scale` to be a JSON array (`[x,y,z]`), not a scalar. A 1.9+ scalar form is rejected.
FIX: Write `"scale": [0.55,0.55,0.55]`.
FAILED: - `"scale": 0.55` copied from a later model format.
VERIFY: VERIFIED — Thermal records "Every model missingno from 1.9+ `"scale": 0.55` scalar".
### MODEL-020 - Register item models at end of preInit; bake runs before `init()`
MOD: OpenBlocks (1.12.2→1.8.9); Baubles (1.12.2→1.8.9); DartCraft (1.5.2→1.8.9); Thermal Expansion
ORIG: 1.5.2, 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9.
CAUSE: The first model bake occurs in `Minecraft.startGame` before mod `init()` executes, and `ModelLoader` bakes preInit→init. Registration after preInit is too late. There is no `ModelRegistryEvent` on 1.8.9. `@ObjectHolder` injection happens **after** preInit, so ...
FIX: Register models (`ModelLoader.setCustomModelResourceLocation`, `ModelBakeEvent` for dynamic models, `registerItemVariants`) at the end of preInit. Use `GameRegistry.findItem` inside preInit when an item reference is needed before `@ObjectHolder` injection.
FAILED: - `ModelLoader.setCustomModelResourceLocation` in `init()` (Thermal `SESSION_HANDOFF.md` §6). - Using `@ObjectHolder` fields during preInit (they are null then).
VERIFY: VERIFIED — OpenBlocks (registry timing), Baubles (`@ObjectHolder` after preInit), DartCraft (binds moved preInit), Thermal (`init` too late).
### MODEL-021 - `ModelBakery.registerItemVariants` is required for every mesh-returnable MRL (else missingno)
MOD: Refined Storage (1.11.2→1.8.9); Thermal Expansion (1.5.2→1.8.9)
ORIG: 1.5.2, 1.11.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 custom item models.
CAUSE: Item model resolution requires the variant name to be present in the `ModelBakery` variant map; an MRL that is produced dynamically by a mesh definition but not registered via `registerItemVariants`/`addVariantName` has no baked model.
FIX: Call `ModelBakery.registerItemVariants` (or `ModelBakery.addVariantName`) for every mesh-returnable MRL. OpenBlocks frames it as "plain variant strings via `ModelBakery.addVariantName` or `registerItemVariants`". Also avoid stale registrations: Extra Utilities...
FAILED: - Assuming a mesh definition alone registers the variant.
VERIFY: VERIFIED — Refined Storage records the failure mode; OpenBlocks documents the registration paths.
### MODEL-022 - A custom `StateMap` suppress the blockstate `inventory` variant (items become missingno)
MOD: Refined Storage (1.11.2→1.8.9)
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: applies to any 1.8.9 mod combining custom state mapping with block-backed items.
CAUSE: A custom `StateMap` (from a custom `IStateMapper`) suppresses the default blockstate `inventory` variant; with it suppressed, the block→item model has no MRL and resolves to missingno.
FIX: Ensure the item path still resolves, e.g. via `registerItemVariants`/explicit inventory mapping, so the custom StateMap does not remove the inventory variant.
FAILED: - Providing a custom state mapper without ensuring the `inventory` variant still resolves.
VERIFY: PARTIALLY_VERIFIED — documented as a failure mode plus the general `registerItemVariants` fix; the audit did not re-run the bake.
### MODEL-023 - `IModel.bake` on 1.8.9 returns `IFlexibleBakedModel`, not `IBakedModel`
MOD: Refined Storage (1.11.2→1.8.9)
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: any 1.8.9 custom `IModel`.
CAUSE: On 1.8.9 `IModel.bake` returns `IFlexibleBakedModel`; the later `IBakedModel` return type does not match, so the override is wrong.
FIX: Implement `IModel.bake` with the `IFlexibleBakedModel` return type on 1.8.9.
FAILED: - Declaring `bake(...)` returning `IBakedModel` (broke the override — "initial edit broke the override").
VERIFY: PARTIALLY_VERIFIED — recorded as a failure mode and fix; no runtime quote.
### MODEL-024 - Item model FILE resolution from variant names; `#inventory` stripping; `accepts()` prefix
MOD: OpenBlocks (1.12.2→1.8.9); Refined Storage (1.11.2→1.8.9)
ORIG: 1.11.2, 1.12.2 | TARGET: 1.8.9
UNIV: relevant to 1.8.9 custom model loaders / mesh definitions.
CAUSE: Partially resolved in docs: - An initial theory that `ModelResourceLocation.toString()` form (`name#inventory`) breaks file lookup was declared **WRONG**; Forge's `ModelBakery.java.patch` strips `#.*` before mapping to `domain:item/path`, so plain and MRL vari...
FIX: - Rely on Forge's MRL `#` stripping; register the variant strings that map to the intended file. - For a custom loader, match against the `block/`-prefixed location (or point the blockstate at the intended target, e.g. `disk_drive_smart`). Refined Storage fixe...
FAILED: - Assuming the `#inventory` form breaks file lookup (disproven). - A custom loader `accepts()` matching against a path without the `block/` prefix.
VERIFY: PARTIALLY_VERIFIED / REJECTED for the disproven theory — OpenBlocks explicitly marks the old `#inventory` theory WRONG ("the old … theory is WRONG"); Refined Storage proves the `ac...
### MODEL-025 - UV / atlas bleed: `uvLocked=false` and half-texel UV inset
MOD: IC2 Classic (1.7.10→1.8.9); IC2C port (1.10.2→1.8.9)
ORIG: 1.7.10 / 1.10.2 | TARGET: 1.8.9
UNIV: applicable to 1.8.9 models with tightly packed sprites.
CAUSE: Adjacent atlas sprites share edges; without an inset, sampling can catch a neighbour's texels. Crossed plant quads also need `ao` disabled.
FIX: Use `"ao": false` for crossed plant quads and `"uvLocked": false` plus a half-texel UV inset for atlas bleed (IC2). This is a workaround for atlas edge sampling; label it a workaround.
FAILED: None documented beyond the missing flags/inset.
VERIFY: PARTIALLY_VERIFIED — recorded as a repeated solution; the M10 user retest was "PENDING" at audit time.
### MODEL-026 - JSON encoding pitfalls: UTF-8 BOM, comma decimals, missing `uv`
MOD: BuildCraft (1.5.2→1.8.9); LP/tinkers reference
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: relevant to any generated 1.8.9 asset pipeline.
CAUSE: 1.8.9's JSON parser rejects a leading BOM and non-dot decimals; a face with no `uv` gets a default that may be wrong. The BOM/comma issues come from generating JSON with a locale/encoding that is not invariant.
FIX: Regenerate assets with invariant culture and BOM-free output (BuildCraft's repeated solution); supply explicit `uv` where geometry relies on it.
FAILED: - Generating assets with a culture that writes commas for decimals. - Emitting files with a UTF-8 BOM.
VERIFY: VERIFIED — BuildCraft records both the failures (slice 10, slice 11) and the invariant-culture / BOM-free regeneration fix.
### MODEL-027 - Stale/duplicate registrations and duplicate lang keys regress assets
MOD: Extra Utilities (1.12.2→1.8.9); BuildCraft (1.5.2→1.8.9)
ORIG: 1.5.2, 1.12.2 | TARGET: 1.8.9
UNIV: hygiene rule.
CAUSE: Extra Utilities: "stale `registerItemVariants` left beside new live registration → regression" — i.e. two competing registrations for the same variants. `Root cause not established in the documentation.` for the duplicate-lang-key detail beyond the audit flag.
FIX: Remove the superseded registration; de-duplicate lang keys.
FAILED: - Leaving the old registration in place when adding a new one.
VERIFY: PARTIALLY_VERIFIED — EU records the regression; BuildCraft records the duplicate-lang audit defect. Root cause for the lang duplicate is not established.

########## FILE: 03_rendering_tesr.md ##########
### RENDER-001 - Static geometry uses baked models; dynamic/neighbour geometry uses TESR or smart model
MOD: Extra Utilities; Thermal Expansion (classic 1.5.2 and archive 1.7.10); OpenBlocks; IC2 Classic
ORIG: 1.7.10 / 1.5.2 / 1.12.2 / 1.10.2 (per source) | TARGET: 1.8.9 (Forge 11.15.1.2318, MCP stable_22)
UNIV: The general selection rule (static → baked; dynamic → TESR/smart model); absence of custom render types/ISBRH on 1.8.9.
CAUSE: 1.8.9 removed `ISimpleBlockRenderingHandler` / `IItemRenderer` / per-feature `renderId*` registration; static axes-aligned geometry should be baked, dynamic/runtime geometry must be a TESR.
FIX: - "Decision: baked block/item JSON models, no TESR" for static axis-aligned geometry (repeated per module). — `extrautilities-1.8.9\RENDERING.md` line 3. - Retain TESR only for animated overlays: enchanted-spike glint, angel-ring wings, Strongbox lid, Tank flu...
FAILED: - Converting a TESR to baked rendering for performance alone is explicitly forbidden: "never convert a TESR to baked rendering for performance alone (master §11)". — `por...
VERIFY: Extra Utilities: "All user-verified in game" for M1–M15 per `PORTING_STATUS.md` line 4 (documentation-asserted). Thermal archive energy-cell and dynamo closed/user-verified. IC2 ba...
### RENDER-002 - `BlockContainer#getRenderType()` default is `-1` (block invisible)
MOD: OpenBlocks (Tank); Extra Utilities (Trading Post); AE1 (1.5.2 controller)
ORIG:  | TARGET: 
UNIV: Any mod sub-classing `BlockContainer` (or `TileEntity`-bearing block) on 1.8.9.
CAUSE: 1.8.9 `BlockContainer.getRenderType()` returns `-1` (INVISIBLE) by default (VERIFIED via `javap`: `iconst_m1`); `BlockRendererDispatcher.renderBlock` only renders the baked model when `getRenderType() == 3`. — `openblocks\...\ARCHITECTURE.md` `### Tank`.
FIX: - Override `getRenderType()` to return `3` (MODEL). — `openblocks\...\ARCHITECTURE.md` "Fix: `BlockTank.getRenderType()` returns 3 (MODEL)."; `extrautilities-1.8.9\PORTING_LOG.md` `### M10c` ("overrode to 3, else invisible"); `staging\_audit\ae1-189.md` §K (AE...
FAILED: - None documented for this specific issue (the fix was direct).
VERIFY: OpenBlocks: documentation states VERIFIED via `javap`. Extra Utilities M10c user-verified in game. Thermal `-1` drops digging particles.
### RENDER-003 - TESR-only blocks ship no blockstate; `builtin/entity` routes TEISR
MOD: IC2 Classic (both ports)
ORIG: 1.7.10 and 1.10.2 | TARGET: 1.8.9
UNIV: Any TESR-only block needing break/sprint particles on 1.8.9.
CAUSE: TESR-only blocks (`getRenderType()==2`) follow the vanilla `chest` pattern and ship no blockstate file; `builtin/entity` in a blockstate resolves to a nonexistent block model and warns per variant. — `ic2 classic\RENDERING_NOTES.md` #4.
FIX: - Follow the verified `builtin/entity`/TEISR routing; provide a particle-carrier blockstate **where break/sprint particles are required**. — same heading. - OpenBlocks Fan (fix loop 2): render type 2 ships no baked model so the particle lookup fell back to the...
FAILED: - "do **not** invent a normal blockstate model just to satisfy the loader" — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Model location / bake-key rule.
VERIFY: IC2: documented as verified rule (in-game batches). OpenBlocks: user screenshots for the fan fix.
### RENDER-004 - `ISmartBlockModel`/`getExtendedState` for neighbour/state-dependent geometry
MOD: IC2 Classic (cables); OpenBlocks (Tank frame, Vacuum Hopper, Fan); Thermal archive (Dynamo); BuildCraft (pipes); Refined Storage (...
ORIG: 1.10.2 / 1.12.2 / 1.7.10 / 1.5.2 / 1.9.4 / 1.11.2 | TARGET: 1.8.9
UNIV: The mechanism for any dynamic-geometry block that must render through the chunk pipeline.
CAUSE: 1.8.9 `IBakedModel` has **no state argument** and no per-block world/pos context; a static baked model cannot read the TE. — `porting ic2c to 1.8.9 project\PORTING\ARCHITECTURE.md` §L (cited in `staging\_audit\ic2-classic.md` §K.3).
FIX: - (B) `getExtendedState` carries TE-derived sprite/geometry data as **unlisted properties**, and an `ISmartBlockModel` chooses/creates quads. No block/NBT/network changes. "Chosen (smallest correct diff; M04-proven mechanism)." — `ic2 classic\RENDERING_MIGRATI...
FAILED: - (A) "move facing/active into the block state (backport shape) — touches every block, NBT, network, placement" (rejected as too large). — `ic2 classic\RENDERING_MIGRATIO...
VERIFY: IC2 storage slice done (jar, user test pending at time of that doc); IC2 cable migration later done (jars `A0DC495D`/`C4EA90EE`). OpenBlocks TankFrameModel / Hopper model verified ...
### RENDER-005 - Bake is keyed by blockstate location, not model location; registry name must match
MOD: IC2 Classic; Refined Storage; BuildCraft
ORIG:  | TARGET: 
UNIV: Any programmatic `ModelBakeEvent` model install on 1.8.9.
CAUSE: Bakes are keyed by the **blockstate/modelled state location**; `ModelBakery.registerItemVariants` is required for every mesh-returnable MRL or the item is missingno. Registering the wrong registry name (e.g. `"cable"` vs `"cableBlock"`) silently installs nothi...
FIX: - Install at the exact registered block name + blockstate MRL (e.g. `ic2:cableBlock#meta=N`) and register item variants for every mesh MRL. — `ic2 classic\RENDERING_MIGRATION.md` §Post-deploy regression fix; `staging\_audit\refined-storage.md` §K #5. - Forge 1...
FAILED: - First cable deploy used name `"cable"`, but the registry name is `"cableBlock"`; nothing installed; user report "cables are full block". — `ic2 classic\RENDERING_MIGRAT...
VERIFY: IC2: user report + regression fix (`C4EA90EE`). Refined Storage: user-reported crash fixed.
### RENDER-006 - `GlStateManager` use in TESRs; GL state restore; 1.8.9 lighting ON/OFF
MOD: BuildCraft; IC2 Classic; Actually Additions; Extra Utilities
ORIG:  | TARGET: 
UNIV: All 1.8.9 TESRs.
CAUSE: The TESR pass runs with entity GL lighting ON, while BLOCK quads expect it OFF (lightmap only). The source may have disabled lighting; the port must restore the same state around each batch. — `ic2 classic\RENDERING_NOTES.md` #2.
FIX: - Use `GlStateManager`; "`GlStateManager` exposes the `GL11` push/pop/translate/rotate/scale/lighting operations." — `staging\_audit\buildcraft.md` §K.1, cit. `API_DELTA.md` slice 6. - "Use `disableLighting` + alpha cutout around each batch, restored after (`R...
FAILED: - "do not port newer-version GL code blindly" — `actually additions\PORTING\RENDERING.md` §Lighting/GL state.
VERIFY: BuildCraft: slice 6 closed/client-verified. IC2: verified in-game (batches 2–7). AE1: documented.
### RENDER-007 - `FastTESR` exists in 1.8.9 but uses the `WorldRenderer` signature
MOD: OpenBlocks (Tank, Fan)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: Porting TESR/FastTESR between 1.12.2 and 1.8.9.
CAUSE: 1.8.9 `FastTESR` has the `(…, WorldRenderer)` signature rather than `BufferBuilder`. — `openblocks\...\ARCHITECTURE.md` `### Tank`.
FIX: - "`FastTESR` EXISTS in 1.8.9 (VERIFIED via javap) with `(…, WorldRenderer)` signature — renderer port is mechanical (`BufferBuilder` → `WorldRenderer`; API exists: pos/color/tex/lightmap/endVertex/setTranslation all VERIFIED)." — same heading. - Fan: `TileEnt...
FAILED: - None documented; the port is described as mechanical.
VERIFY: OpenBlocks Tank/Fan rendering user-verified (fan after fix loops).
### RENDER-008 - BLOCK quads: POSITION/COLOR/TEX/LIGHTMAP, no NORMAL; ITEM quads add NORMAL+PADDING
MOD: IC2 Classic; Actually Additions; Refined Storage; OpenBlocks
ORIG:  | TARGET: 
UNIV: All manual 1.8.9 world/item quad emission.
CAUSE: BLOCK vertex order is POSITION, COLOR, TEX, LIGHTMAP and there is **no NORMAL element** — calling `.normal()` overwrites the POSITION. ITEM format is POSITION, COLOR, TEX, NORMAL, PADDING_1B. `UnpackedBakedQuad.Builder` must receive every required element or "...
FIX: - BLOCK: emit `POSITION, COLOR, TEXTURE, LIGHTMAP`; never `.normal()`. ITEM: `POSITION, COLOR, TEXTURE, NORMAL, PADDING_1B`; no LIGHTMAP. Emit every required element. — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Vertex rules. - "IME-BLOCK quads emit...
FAILED: - `RenderCable.quad()` wrote BLOCK vertices as `pos/tex/color/lightmap/normal` (wrong order + NORMAL), producing black slabs/horizon spikes. — `staging\_audit\ic2-classic...
VERIFY: IC2: fixed and verified in-game (batches). Refined Storage: documented. OpenBlocks: crash fixed.
### RENDER-009 - Per-quad diffuse: `FaceBakery` values, no per-quad diffuse opt-out; `ao=false`
MOD: IC2 Classic; Extra Utilities; Thermal archive
ORIG: 1.10.2 / 1.7.10 | TARGET: 1.8.9
UNIV: Any baked conversion of a source TESR with custom shading.
CAUSE: Baked BLOCK quads use `FaceBakery` diffuse (DOWN 0.5, UP 1.0, N/S 0.8, W/E 0.6). 1.8.9 has **no per-quad diffuse opt-out** (the 1.10.2 flag Extra Utilities 2 relies on is absent). `LightUtil.renderQuadColor`/`RenderItem` overwrite baked vertex colours. — `port...
FIX: - "`FaceBakery` diffuse values to preserve: DOWN 0.5, UP 1.0, N/S 0.8, W/E 0.6; use `ao=false` where the verified path needs it." — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`. - Where the source's per-face neighbour-light path must be preserved, veri...
FAILED: - Extra Utilities spikes: pre-shaded item quads double-darkened under GUI lights. Fix: "Item quads carry unshaded white, NOT the world shades (M3i — 1.8.9 has no per-quad...
VERIFY: Extra Utilities M3i/M15 user-verified. IC2 brightness parity noted as a required verification, not yet proven in the migration doc.
### RENDER-010 - Opaque TESR cells store 0 light → light per-face from the neighbour
MOD: IC2 Classic (cables/machines)
ORIG:  | TARGET: 
UNIV: TESR rendering of opaque blocks on 1.8.9.
CAUSE: "The center cell stores 0 light, so `getMixedBrightnessForBlock` is always black." — `ic2 classic\RENDERING_NOTES.md` #3.
FIX: - "Light per-face from the neighbor cell in the face-normal direction (baked-quad rule)." — same heading. - Note the contrast for cables: cables are non-opaque so the center cell holds real light and the TESR keeps center-cell light like the 1.7.10 source; mac...
FAILED: - None documented.
VERIFY: IC2: "all verified in-game, batches 2–7" (documentation-asserted).
### RENDER-011 - Multi-pass renderers: port every pass (two-pass cable/controller/machine)
MOD: Applied Energistics (1.5.2→1.8.9); Thermal archive (pulverizer/fluid machines)
ORIG:  | TARGET: 
UNIV: Any source renderer with `getRenderBlockPass()`/multi-pass ISBRH.
CAUSE: The 1.7.10/1.5.2 source used two render passes (e.g. `getRenderBlockPass()`/ISBRH second pass); porting only one pass loses the second layer. AE1 root cause: "Base ME cable missing / storage bus single-pass → two-pass 0.11 core + 0.18 sleeve". — `staging\_audi...
FIX: - Reproduce both passes. AE1: "1.5.2 cable is **two passes**: 0.11 coloured (or `MECableClear` when uncoloured) core + 0.18 `MECable` sleeve that appears only next to a non-cable node (`isCovered`)." — `staging\_audit\ae1-189.md` §K. - Thermal machine trim pas...
FAILED: - Porting only the base pass (repeated-mistake class in AE1 §M: "Porting only one pass of a multi-pass renderer").
VERIFY: AE1: client fixes 2/3 deployed, awaiting retest (per AE1 audit). Thermal: user-verified 2026-09-22 (fluid faces), pulverizer user-verified.
### RENDER-012 - Coplanar overlays / meter seams z-fight; use panel + overlay or explicit eps
MOD: Applied Energistics (1.5.2→1.8.9); Thermal classic (1.5.2→1.8.9); Thermal archive
ORIG:  | TARGET: 
UNIV: Overlay/meter rendering on any 1.8.9 baked or TESR geometry.
CAUSE: Two quads on the same plane z-fight; and a trim quad using a transparent sprite can still draw opaque (brown) if emitted over the wrong face. — `staging\_audit\thermal-expansion.md` §G `CF2-1`, `CF2-2`.
FIX: - Draw the overlay on a distinct plane or use the source's measured epsilon/inset. AE1: "Opaque composited `controllerfront.png`" and "panel + overlay coplanar" with a "half-texel-inset indicator" for the ME Drive front. — `staging\_audit\ae1-189.md` §G. - The...
FAILED: - Six coplanar nested cubes (thermal `CF2-1`) z-fought → fixed to one cube, one quad per face. - AE1 controller "meter seam" → panel + overlay coplanar. - Thermal archive...
VERIFY: AE1: client fixes deployed, awaiting retest. Thermal archive: cell user-verified; fluid-machine recipe user-verified 2026-09-22.
### RENDER-013 - Entity renderer registration: `IRenderFactory`, register during client preInit
MOD: BuildCraft; OpenBlocks; IC2 Classic
ORIG:  | TARGET: 
UNIV: Entity renderers on 1.8.9.
CAUSE: 1.8.9 uses `RenderingRegistry.registerEntityRenderingHandler(Class, IRenderFactory)`, and "factories must be registered during client preInit because `RenderManager` consumes the map in its constructor." — `staging\_audit\buildcraft.md` §K.2. OpenBlocks had to...
FIX: - Register a `Render<Entity>` (or `IRenderFactory`) via `RenderingRegistry.registerEntityRenderingHandler` during client preInit. — `staging\_audit\buildcraft.md` §K.2; `openblocks\...\ARCHITECTURE.md` `### Hang Glider` ("`RenderingRegistry.registerEntityRende...
FAILED: - Relying on a later-version superclass renderer fallback (OpenBlocks XP orb).
VERIFY: BuildCraft: slices client-verified. OpenBlocks: Hang Glider user-verified. Thermal Florb: NOT STARTED (stub).
### RENDER-014 - `RendererLivingEntity` third-person flip: vanilla block-item roll 170 (not 0)
MOD: Extra Utilities (spike item M3h, drum M15)
ORIG:  | TARGET: 
UNIV: Asymmetric 3D ItemBlock held-item transforms on 1.8.9.
CAUSE: "Third-person held items render inside `RendererLivingEntity`, whose model matrix includes `scale(-1,-1,1)`, so roll 0 leaves the drum inverted and its top face unlit (M15 fix round 13, vanilla `dirt.json`/spike parity)." — `extrautilities-1.8.9\RENDERING.md` ...
FIX: - Use the vanilla block-item `display.thirdperson` transform **with roll 170** (rotation [10,-45,170], translation [0,1.5,-2.75], scale 0.375), matching vanilla `dirt.json`/spike parity. — `extrautilities-1.8.9\RENDERING.md` `## Drum (M15)`; `staging\_audit\ex...
FAILED: - M15 fix round 12 dropped the third-person 170 roll ("the drum is vertically symmetric; the verified reference port uses 0") — superseded by fix round 13 which restored ...
VERIFY: User-verified in game (Extra Utilities M3, M15).
### RENDER-015 - Render layers / alpha / translucency: SOLID/CUTOUT/TRANSLUCENT; item quads stock src-alpha
MOD: Extra Utilities; Thermal classic; OpenBlocks
ORIG:  | TARGET: 
UNIV: Any block with non-opaque textures on 1.8.9.
CAUSE: Render layer must be set (`getBlockLayer()=CUTOUT`) or transparent sprite texels render opaque (SOLID). — `staging\_audit\extrautilities.md` §K (cit. `## Milestone 1` item 12; `## Milestone 4` item 3).
FIX: - "Render layers: SOLID = opaque, CUTOUT = cutout, TRANSLUCENT = blending." — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Textures/UV. - 1.8.9 blends item quads with stock src-alpha in hand and GUI; bake alpha directly. — `staging\_audit\extrautiliti...
FAILED: - SOLID layer with a transparent-trim sprite → opaque white seams (Extra Utilities M4, M10a; same mistake documented twice, §M). - Baked JSON has no per-layer alpha; alph...
VERIFY: Extra Utilities: multiple fixes user-verified. Thermal classic: engine atlas split / opaque core PNGs (documented). OpenBlocks: tank item crash fixed.
### RENDER-016 - `isGlobalRenderer()` absent in 1.8.9 → global rendering via `RenderWorldLastEvent`
MOD: Actually Additions (laser relay)
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: World-spanning beams/lines on 1.8.9.
CAUSE: "`isGlobalRenderer()` does not exist in 1.8.9 → a TESR is frustum-culled; global rendering must use `RenderWorldLastEvent`." — `staging\_audit\actually-additions.md` §K (cit. `PORTING_LOG.md` `## SLICE 2b` item 2).
FIX: - Replace the TESR with a `RenderWorldLastEvent` handler. — `staging\_audit\actually-additions.md` §G (`## SLICE 2b`).
FAILED: - "First-attempt laser rendering approach (per-endpoint TESR) failed and had to be redone: `## SLICE 2` (TESR registered) vs `## SLICE 2b` item 2 ('removed the TESR (`Ren...
VERIFY: AA: laser disappearing fixed by the replacement; client visual check was "pending"/"not yet verified in-game" at audit time per AA §O.
### RENDER-017 - 1.8.9 model-pipeline landmines (`parent`+`elements`, `builtin/generated`, `block/cube`)
MOD: multiple (IC2 Classic, Actually Additions, Extra Utilities, OpenBlocks, BuildCraft, Refined Storage)
ORIG:  | TARGET: 
UNIV: All 1.8.9 JSON model authoring.
CAUSE: `ModelBlock.Deserializer` throws on `"parent"` + `"elements"` together (`found both`); `item/generated` / `block/block` / bare `cube` do not exist in 1.8.9. — `porting ic2c to 1.8.9 project\PORTING\RENDERING.md`; `actually additions\PORTING\RENDERING.md`.
FIX: - Flats use `builtin/generated`; cubes use `block/cube`; never combine `parent`+`elements`; no `multipart` in 1.8.9 → expand into `variants`; sub-cube item models are elements-only with **no** parent (vanilla `pressure_plate_up` precedent); transforms fall bac...
FAILED: - 1.9+ `item/generated` parent (missing in 1.8.9) — recurring across mods (IC2, AA, thermal, OpenBlocks, Refined Storage). - `"parent"` + `"elements"` in one file (IC2 ba...
VERIFY: Verified across several mods (repeated fix rounds); "0/1595 vanilla models combine them" (IC2 batch 9).
### RENDER-018 - Flat item / block-item `display` transforms are required and version-specific
MOD: OpenBlocks; Refined Storage; Extra Utilities; IC2 Classic; thermal
ORIG:  | TARGET: 
UNIV: All flat and block item models on 1.8.9.
CAUSE: 1.8.9 `builtin/generated` does **not** carry the implicit hand transforms that 1.9's `item/generated` carries; the parent load inside `resolveDependencies` threw a FileNotFoundException (logged only by variant). — OpenBlocks "Item models ROOT CAUSE (fix loop 4...
FIX: - Flat items: `parent: builtin/generated` + explicit vanilla 1.8.9 `display` (thirdperson rot [-90,0,0]/trans [0,1,-3]/scale 0.55; firstperson [0,-135,25]/[0,4,2]/1.7 — from `iron_ingot`/redstone-family, or dandelion for cross items). — `staging\_audit\refined...
FAILED: - Copying 1.12.2 `item/generated` parent (does not exist) — OpenBlocks fix loops 1–4 chased the wrong file for four probe cycles. - Copying 1.12.2 `thirdperson_righthand`...
VERIFY: OpenBlocks user-verified FPP/TPP; Refined Storage documented repeatedly; IC2 user test pending at that doc's time; Extra Utilities user-verified.
### RENDER-019 - Texture stitching: lazily-baked model textures must be registered at `TextureStitchEvent.Pre`; never register the same file twice
MOD: OpenBlocks (Vacuum Hopper nozzle); Thermal classic (energy cell core)
ORIG:  | TARGET: 
UNIV: Any programmatically/lazily-baked 1.8.9 model.
CAUSE: "models baked LAZILY at runtime via `ModelLoaderRegistry` (smart-model pieces) never pass through the blockstate bake, so their textures are never stitched into the atlas". — `openblocks\...\ARCHITECTURE.md` Vacuum Hopper. Separately, `TextureMap.registerSprit...
FIX: - "STANDING LESSON: any lazily-baked model texture must be registered explicitly at `TextureStitchEvent.Pre`." — OpenBlocks Vacuum Hopper. - "Never register the same texture file twice" — share one sprite object between keys that resolve to the same file. — `s...
FAILED: - Assuming a smart-model piece's texture auto-stitches because the body renders (tank edges "never hit this because they reuse the already-stitched tank sprite"). — OpenB...
VERIFY: OpenBlocks: fixed (nozzles correct). Thermal: documented recurrence.
### RENDER-020 - Baked cable migration attempted and rejected in-game (keep TESR)
MOD: IC2 Classic (1.7.10→1.8.9)
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: Neighbour-dependent dynamic geometry migration.
CAUSE: "Root cause not established in the documentation." (The prototype "broke things in-game" but the document does not name the mechanism.)
FIX: - Keep the TESR for cables. Later (2026-11-30) a fresh migration reused the 1.10.2 backport's working `ISmartBlockModel` mechanism and was accepted ("Cables were previously rejected as baked (`c5bc977`); this pass uses the backport's working `ISmartBlockModel`...
FAILED: - The flag-gated prototype (`e317d7d`): `CableExtendedState` + `CableBakedModel` transcribing the TESR's 7-case box tree into ITEM-format quads; "The prototype broke thin...
VERIFY: First attempt: rejected in-game by user, reverted; rebuilt jar byte-identical to approved jar. Second attempt (2026-11-30): deployed `A0DC495D` then fixed `C4EA90EE`; user test.
### RENDER-021 - TESR renders a frame late during chunk-mesh rebuild (F3+A flicker)
MOD: Thermal Expansion (1.7.10→1.8.9 archive)
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: TESR overlays that should track chunk geometry exactly.
CAUSE: "TESR renders a frame late during chunk-mesh rebuilds — unfixable in a TESR". — `archive\thermal series\RENDERING.md` §R5.
FIX: - Move the overlay into the chunk pipeline: "TESR DELETED, replaced by `render/BakedMachineModel` (ISmartBlockModel over ExtendedBlockState sideCache, FaceBakery trim quads in chunk mesh — the true 1.7.10 pass-1 equivalent, world light/AO automatic)." — same h...
FAILED: - The `RenderMachineOverlay` TESR (trim quads) tolerated the flicker until "persistent F3+A flicker ... plus the dark/bright lighting reports forced the structural fix". ...
VERIFY: Thermal pulverizer: user-verified round by round (documentation-asserted).
### RENDER-022 - Multi-frame (animated) textures need `.png.mcmeta`; atlas rejects non-square/non-animated
MOD: Thermal classic
ORIG:  | TARGET: 
UNIV: 1.8.9 texture atlas authoring.
CAUSE: "Multi-frame texture (height ≠ width) must ship `.png.mcmeta` (`{"animation":{}}`) or the stitcher rejects it (`broken aspect ratio and not an animation`)." — `staging\_audit\thermal-expansion.md` §K. Same for BuildCraft 64x32 sheets (rescaled to 64x64). — `st...
FIX: - Ship `.png.mcmeta` (`{"animation":{}}`) for height≠width animated textures; for non-square static sheets, split into a square atlas copy + a particle crop, or nearest-neighbour row duplicate to 64x64 so existing UVs stay valid. — `staging\_audit\thermal-expa...
FAILED: - 64x32 model sheets fed to the block atlas (BuildCraft engines/hopper). - Missing `.png.mcmeta` on an animated strip (thermal recurring: `S2-F1-3`, `S3-F1-1`, `S6-F2-2`)...
VERIFY: Thermal/BuildCraft: fixes user-verified per their logs.

########## FILE: 04_registration_lifecycle_events.md ##########
### REG-001 - `@SideOnly(CLIENT)` class loaded on the server throws via FML `SideTransformer`
MOD: Mekanism
ORIG: 1.7.10 (PORTING_LOG entries are prefixed "Original (1.7... | TARGET: 1.8.9 (Forge 11.15.1.2318, MCP stable_22)
UNIV: Yes — the FML `SideTransformer` mechanism applies to every 1.8.9 mod.
CAUSE: FML's `SideTransformer` rewrites mod classes at load time. A class annotated `@SideOnly(CLIENT)` is rejected on the server with `RuntimeException` ("Attempted to load class … for invalid side SERVER"). The same transformer *removes* fields and methods annotate...
FIX: Ensure `@SideOnly(Side.CLIENT)` classes are reached only from client-only code paths (client proxy / client-only classes), never from a class that the dedicated server loads.
FAILED: None documented for the class-level case.
VERIFY: Server-side load/reachability is what is verified, not gameplay: `mekanism/PORTING/PORTING_LOG.md` FIX-1 test line "`net.minecraft.client` and invalid-side patterns gone from the s...
### REG-002 - `@ObjectHolder` classes are force-loaded in preInit, so any client-only member crashes the server
MOD: Mekanism
ORIG: 1.7.10 (per PORTING_LOG "Original (1.7.10)" entries) | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for any mod whose `@ObjectHolder` classes mix client-only members.
CAUSE: `ObjectHolderRegistry.findObjectHolders` (reached via `ObjectHolderRegistry.scanTarget` / `Loader.preinitializeMods`) calls `Class.forName(name, true, cl)` for every `@ObjectHolder` class. `true` runs static initialisers. Any client-only member — a field type,...
FIX: Remove client-only imports/fields/`ModelLoader` calls from the common `@ObjectHolder` classes and move the client-only registration into the client proxy (`ClientProxy.registerBlockRenders()` and `GeneratorsClientProxy.registerBlockRenders()` in Mekanism).
FAILED: Keeping the client-only state-mapper field/method inside the common `@ObjectHolder` class (the original shape) — it crashes the dedicated server.
VERIFY: Mekanism FIX-1 test: "`net.minecraft.client` and invalid-side patterns gone from the server log"; server reaches the end of preInit. `BUILD_VERIFIED` (server log), not a gameplay t...
### REG-003 - `@SideOnly(CLIENT)` on a static field with an initializer leaves a dangling `<clinit>` `putstatic`
MOD: Mekanism
ORIG: 1.7.10 (per PORTING_LOG "Original (1.7.10)" entries) | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (any 1.8.9 mod with client-only static fields with initialisers).
CAUSE: `SideTransformer` removes a `@SideOnly(CLIENT)` static field on the server, but it does **not** clean the `<clinit>` code that initialises it. The initialiser therefore still executes a dangling `putstatic` to the removed field → `NoSuchFieldError`. Observed w...
FIX: Move the model locations (and the method that uses them, e.g. `getWalkieTalkieModel(int)`) into a client-only class (`ClientProxy`) and update the client references.
FAILED: Using `@SideOnly(CLIENT)` on the static field — "is *not* a fix: `SideTransformer` removes the field but leaves the `<clinit>` `putstatic`, giving `NoSuchFieldError`."
VERIFY: Mekanism FIX-2 test: "server boots past item registration." `BUILD_VERIFIED` (server boot), not gameplay.
### REG-004 - `@ObjectHolder` public-field injection happens AFTER preInit (fields are null during preInit)
MOD: Baubles (source tree "1.12.2 (1.5.2)")
ORIG: 1.12.2 / Baubles 1.5.2 (source target 1.8.9) | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for 1.8.9 `@ObjectHolder` users.
CAUSE: `@ObjectHolder` injection runs **after** preInit (documented as verified "in `Loader`"). Code in preInit that reads the holder field (e.g. the item model-bound path via `ItemRing.RING`) sees `null`.
FIX: Inside preInit, look the object up with `GameRegistry.findItem(MODID, name)` instead of the holder field; the model bind uses `ModelLoader.setCustomModelResourceLocation` at the end of preInit.
FAILED: Reading the `@ObjectHolder`-annotated field during preInit (the source pattern relied on it being populated).
VERIFY: Documented as a "LIFECYCLE hazard, documented" in the M3a section; the build was green (`BUILD_VERIFIED`), client visual test was "AWAITING USER TEST" at that entry. Not runtime-pr...
### REG-005 - A `@SideOnly(CLIENT)`-stripped method is absent on the server → `NoSuchMethodError`
MOD: BuildCraft
ORIG: 1.5.2 (BuildCraft 3.7.4) | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (any direct server call to a `@SideOnly(CLIENT)` method).
CAUSE: `IBlockAccess` declares `getCombinedLight` `@SideOnly(CLIENT)`, and Forge strips it from the dedicated-server `World`. A direct call therefore compiles but throws `NoSuchMethodError` in `runServer`.
FIX: Route the call through a side-aware proxy: a base proxy method that returns 0, overridden on the client (`CoreProxy.getPackedLight` / `CoreProxyClient` override, in BuildCraft).
FAILED: Calling `World.getCombinedLight` directly (compiles, then `NoSuchMethodError` on server).
VERIFY: Documented as the reason for the proxy ("a direct call compiles but throws `NoSuchMethodError` in `runServer`"). `BUILD_VERIFIED`; server smokes referenced in the same doc.
### REG-006 - Eager server-side allocation of client-only `ModelResourceLocation` → `NoClassDefFoundError`
MOD: IC2 Classic
ORIG: 1.10.2 (source `IC2Classic-1.7.10…` history also presen... | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (any eager construction of a client-only type in server-loaded code).
CAUSE: `ModelResourceLocation` is client-only; eagerly constructing `new ModelResourceLocation[5]` runs the client-only type during server class loading and Forge `SideTransformer` produces `NoClassDefFoundError` on the dedicated server.
FIX: Keep the array as `Object[]` and allocate/construct the `ModelResourceLocation`s lazily inside the `@SideOnly(CLIENT)` model methods.
FAILED: Declaring the field with an eager array allocation (`new ModelResourceLocation[5]`) — crashes the server.
VERIFY: "rev1 smoke crash" is cited as the evidence; the fix is recorded with the `[J]` (javap/build) tag. `BUILD_VERIFIED`; the crash is a runtime server event but is described in the del...
### REG-007 - `EventBus.register(Class)` silently registers nothing on 1.8.9
MOD: Friendly Chests
ORIG: 1.12.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (any 1.8.9 mod that registers a `Class` instead of an instance).
CAUSE: `EventBus.register(Class)` inspects `java.lang.Class`'s methods, finds no `@SubscribeEvent` (the 1.12.2 static-handler pattern does not exist in 1.8.9), and registers **NOTHING** — silently. Registration failure produced no message, so the migration appeared t...
FIX: 1.8.9-idiomatic registration: a public constructor, instance `@SubscribeEvent` methods, and `register(new ChestMigrationHandler())`.
FAILED: Porting the 1.12.2 static-handler registration idiom (`register(SomeHandler.class)` with `static` `@SubscribeEvent` methods) — silently no-op on 1.8.9.
VERIFY: Friendly Chests Session 9 evidence: "NO 'Migrated' line ever appeared"; the registration fix made the "Migrated" lines appear (Sessions 9–11). Runtime behaviour was user-tested on ...
### REG-008 - Two distinct buses: FML lifecycle bus vs `MinecraftForge.EVENT_BUS`
MOD: Applied Energistics 1 (and cross-cutting)
ORIG: 1.5.2 → 1.8.9 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes.
CAUSE: 1.8.9 has two separate event systems: FML lifecycle events (`FMLPreInitializationEvent`, `FMLInitializationEvent`, `FMLPostInitializationEvent`, `FMLServerStartingEvent`, etc.) delivered to `@Mod.EventHandler` methods, and Forge gameplay events posted on `Mine...
FIX: Route lifecycle events through `@Mod.EventHandler` methods on the `@Mod` class; register gameplay event handlers on `MinecraftForge.EVENT_BUS` (see REG-007 for instance registration).
FAILED: Treating all events as one bus (e.g. subscribing to a lifecycle event with `@SubscribeEvent`, or trying to receive a gameplay event through `@Mod.EventHandler`).
VERIFY: Documented as a project rule; not independently runtime-tested in the audit. `BUILD_VERIFIED` at best.
### REG-009 - `@PreInit`/`@Init`/`@PostInit`/`@ServerStarting` are gone → `@Mod.EventHandler`
MOD: BuildCraft (also Thermal Expansion, Applied Energistics)
ORIG: 1.5.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes.
CAUSE: The 1.5.2 annotation model (`@PreInit`, `@Init`, `@PostInit`, `@ServerStarting` on arbitrary methods) was replaced. `FMLModContainer.gatherAnnotations` scans only `@Mod.EventHandler`.
FIX: Annotate each lifecycle/unloading method with `@Mod.EventHandler` and take the matching `FML*Event` parameter (e.g. `FMLPreInitializationEvent`, `FMLInitializationEvent`, `FMLPostInitializationEvent`, `FMLServerStartingEvent`).
FAILED: Keeping the 1.5.2 annotation set.
VERIFY: Row is in the "Verified Mappings" table (verified against `Mod.java` / `FMLModContainer`). `BUILD_VERIFIED`.
### REG-010 - FML requires a public `@Mod` constructor
MOD: Friendly Chests
ORIG: 1.12.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes.
CAUSE: FML's `JavaAdapter` "requires a public `@Mod` constructor"; the ported class had a `private` one.
FIX: Make the `@Mod` class constructor public.
FAILED: `private` (or otherwise non-public) `@Mod` class constructor.
VERIFY: Runtime: first-launch crash, then fixed and redeployed ("Rebuilt, redeployed to `1.8.9(9)`, awaiting retest"). Crash observed at runtime; the fix's runtime success was pending rete...
### REG-011 - No `RegistryEvent.Register<Block/Item>` in 1.8.9 → register during preInit
MOD: Baubles (also Actually Additions)
ORIG: 1.12.2 / 1.11.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for ports from 1.9+ that rely on `RegistryEvent`.
CAUSE: `RegistryEvent.Register<Block/Item>` "does not exist in 1.8.9 (verified absent)"; the registry event system is a 1.9+ feature. `actually additions/PORTING/ASSUMPTIONS.md` likewise lists `RegistryEvent` under "Absent APIs in 1.8.9".
FIX: Register during preInit via `GameRegistry`/`BlockBase#register()` (see REG-015), with item-model binding at the end of preInit (see API-003).
FAILED: Waiting for a `RegistryEvent.Register` to register items/blocks.
VERIFY: "verified absent"; the port moved `ItemRing` registration to preInit. `BUILD_VERIFIED`.
### REG-012 - Nested `AttachCapabilitiesEvent.Item` subscriptions never fire; subscribe to the parent event
MOD: Baubles
ORIG: 1.12.2 (Baubles 1.5.2) | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: The parent-subscription workaround is a 1.8.9-side finding; the docs do not assert it generalises to all mods.
CAUSE: Documented as **not fully resolved**: "Root mechanism not fully explained (registration is silent either way; the EventBus/EventSubscriptionTransformer path was inspected but the exact Item-vs-Entity asymmetry is unresolved)". At the observable level: a subscr...
FIX: Subscribe to the **parent** `AttachCapabilitiesEvent` and filter `instanceof Item`, keeping priority `LOWEST`, the guard logic, and `getItemStack()` usage. (Behaviour identical to the source intent.)
FAILED: Subscribing to the nested `AttachCapabilitiesEvent.Item` type — never fires in this port's experience.
VERIFY: Probe-driven runtime diagnosis: Probe 3 "receives ALL attach events, including 21 ring-Item events". All probes reverted ("source scan + javap confirm zero probe code in jar"). Reb...
### REG-013 - `Capability` has no `cast()` in 1.8.9
MOD: Baubles
ORIG: 1.12.2 (Baubles 1.5.2) | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for ports using `Capability.cast`.
CAUSE: `Capability` has no `cast()` method in 1.8.9 (verified absent).
FIX: Use an unchecked `(T)` cast (`@SuppressWarnings("unchecked")` as needed).
FAILED: Using `Capability.cast(x)` (the newer-source idiom).
VERIFY: "verified absent"; port compiled green. `BUILD_VERIFIED`.
### REG-014 - Registry-name migration via `FMLMissingMappingsEvent` / `MissingMapping.remap` (camelCase ↔ snake_case)
MOD: Actually Additions
ORIG: 1.11.2 (target port); the on-disk 1.8.9 baseline is the... | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: `FMLMissingMappingsEvent` is a standard Forge 1.8.9 facility.
CAUSE: The upstream naming convention differs between versions. `FMLMissingMappingsEvent` is the mechanism for remapping old registry names to new ones on world load.
FIX: Keep existing r26 content under its current names unless the user curates a rename; if renaming to snake_case is chosen, add an `FMLMissingMappingsEvent` table using `MissingMapping.remap(Item/Block)` to preserve r26 worlds (SAVE COMPAT for r26 1.8.9 worlds: y...
FAILED: - A mass rename without a remap table (would break saved worlds). - Conversely, assuming a remap table is needed when names are *not* changed: `ASSUMPTIONS.md`'s later `#...
VERIFY: Present/identical is marked **V** (verified by reading/extracting the real 1.8.9 sources / `javap`). The actual remap implementation is listed as "todo" in `FEATURE_LEDGER.md` row ...
### REG-015 - Item/block registration API: `GameRegistry.registerBlock/registerItem` + `setRegistryName`, lowercase names, `GameData` mod-id prefixing
MOD: Actually Additions / BuildCraft / Applied Energistics / Thermal Expansion (all 1.8.9 ports)
ORIG: 1.11.2 / 1.5.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (the `GameRegistry`/`setRegistryName` model and lowercase rule).
CAUSE: 1.8.9 has no `RegistryEvent.Register` (REG-011). Registration is `GameRegistry.registerBlock` / `registerItem`, and the name is set with `block.setRegistryName(name)` / `item.setRegistryName(name)`. Forge prefixes a block's registry name with the **active mod ...
FIX: Use `GameRegistry.registerBlock`/`registerItem` + `setRegistryName` during preInit, using lowercase names; where the registry domain is module-prefixed, add a client state mapper from the registered block to the asset-domain model. `GameRegistry.findBlock`/`fi...
FAILED: - `new ResourceLocation(modid, name)` registration (newer source idiom). - Mixed-case registry names (e.g. camelCase) — "Registry names MUST be lowercase in 1.8.9 (blocks...
VERIFY: `GameRegistry.registerBlock/registerItem` + `setRegistryName` marked **V** (verified); `findBlock/findItem` and `Block.getBlockFromName` marked **I** (inferred, to re-confirm). Bui...
### REG-016 - `IForgeRegistryEntry` / `IForgeRegistry` do not exist in 1.8.9
MOD: IC2 Classic / Actually Additions
ORIG: 1.10.2 / 1.11.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for ports that introduce `IForgeRegistry*` via serialisation/registries.
CAUSE: `IForgeRegistry`/`IForgeRegistryEntry` are 1.9+ APIs; 1.8.9 uses `RegistryNamespaced` and the per-object `getRegistryName()` (which returns a String — see API-009).
FIX: Resolve by String registry name: `GameRegistry.findBlock`/`findItem` / `Block.getBlockFromName` (marked **I**, to re-confirm); for serialisation, `OutputBuffer.writeForgeEntry(Object)` resolves the 1.8.9 String `getRegistryName()` (Item/Block) or `GameData.get...
FAILED: `OutputBuffer.writeForgeRegistryEntry` / `GameRegistry.findRegistry(...)` / `IForgeRegistryEntry` (the 1.9+ idiom).
VERIFY: Marked `[V]` (verified against 1.8.9 sources) in the IC2 delta; AA lists `IForgeRegistryEntry` → `GameRegistry` names in `## 9`. `BUILD_VERIFIED`.
### REG-017 - Duplicate TileEntity id → `IllegalArgumentException: Duplicate id` at `GameRegistry.registerTileEntity`
MOD: Mekanism
ORIG: 1.7.10 (bug "present upstream") | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (duplicate registration is a general registration hazard).
CAUSE: The same tile-entity ids were registered twice: `TileEntityChemicalOxidizer` → `"ChemicalOxidizer"` and `TileEntityChemicalInfuser` → `"ChemicalInfuser"` were registered in **both** `Mekanism.addEntities()` and `CommonProxy.registerSpecialTileEntities()`. The ...
FIX: Remove the two duplicate lines from `CommonProxy.registerSpecialTileEntities()`, leaving the registration in `Mekanism.addEntities()` (with a `// FIX:` comment).
FAILED: Registering the same tile-entity class/id from two code paths (the upstream shape).
VERIFY: FIX-3 test: "server reaches `Done (…)`; no duplicate-id error." Runtime server boot verified; not a gameplay test. `BUILD_VERIFIED`.

########## FILE: 05_networking_sync.md ##########
### NET-001 - `SimpleNetworkWrapper` replaces the legacy `@NetworkMod` / `IPacketHandler` / `Packet250CustomPayload` stack
MOD: BuildCraft 3.7.4 (primary); also DartCraft Beta 0.1.20, Applied Energistics 1 (rv14.finale3), Thermal Expansion 2.4.6.0
ORIG: 1.5.2 (BuildCraft, DartCraft, Thermal Expansion classic... | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — any 1.8.9 port from a version using `@NetworkMod`/`IPacketHandler`.
CAUSE: 1.8.9/Forge replaced `cpw.mods.fml` packet handling with the Forge `SimpleNetworkWrapper` / `IMessage` / `IMessageHandler` / `MessageContext` netty codec. (Per `lp\LP_1.8.9_PORT_DELTA.md` §1 S4 and `_HARVEST_knowledge.md` → `## K. Reusable Technical Knowledge`...
FIX: Create one `SimpleNetworkWrapper` per channel and register each message class with `registerMessage(IMessageHandler, Class<? extends IMessage>, int discriminator, Side)`: - BuildCraft: `BuildCraftNetwork.register()` creates **one** channel and registers **one*...
FAILED: None documented for the API replacement itself. (DartCraft documents that reusing the 1.5.2 numeric packet IDs as `SimpleNetworkWrapper` discriminators is **not** possibl...
VERIFY: BUILD_VERIFIED for BuildCraft (`javap` on production bytecode shows both `registerMessage` calls; `TEST_MATRIX.md` S4-J2 PASS). DartCraft: 15 discriminator binds registered without...
### NET-002 - Network handlers run off the game thread; schedule with `addScheduledTask`
MOD: BuildCraft 3.7.4; also DartCraft, Applied Energistics 1, Thermal Expansion, offhand
ORIG: 1.5.2 / 1.6.4 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — any 1.8.9 `IMessageHandler` that touches world/GUI state.
CAUSE: Forge 1.8.9 delivers `IMessage`s on the netty I/O thread; the old `@NetworkMod` handler was also netty-side but the code often assumed otherwise. (`API_DELTA.md` BuildCraft: "1.8.9 simple-channel handlers run off the game thread"; DartCraft `M03_FEASIBILITY.md...
FIX: Schedule the work on the owning thread using `MessageContext.side` to choose the scheduler: - BuildCraft: `CoreProxy.schedulePacketTask` calls `MinecraftServer.addScheduledTask` for `Side.SERVER` and `Minecraft.addScheduledTask` for `Side.CLIENT`. - AE1 (1.8.9...
FAILED: Running world/GUI mutations directly inside the handler (the source 1.5.2/1.7.10 behaviour). This is the documented cause of the Mekanism portable-teleporter disconnect (...
VERIFY: BUILD_VERIFIED: BuildCraft production `javap` shows `MinecraftServer.func_152344_a` and `Minecraft.func_152344_a` call sites (`evidence\build_artifact_slice4.txt` lines 48/56); `TE...
### NET-003 - 1.7.10 has no server `addScheduledTask`; use a tick-drained network queue
MOD: Applied Energistics 1 (AE1, 1.6.4 → 1.7.10 port)
ORIG: 1.6.4 | TARGET: 1.7.10 / Forge 10.13.4.1614
UNIV: No — this is a target-version fact.
CAUSE: The 1.7.10 Forge API lacks the `IThreadListener`/`addScheduledTask` mechanism present in 1.8.9 (explicitly stated in `lp-tinkers-ae1.md` line 448: "no server `addScheduledTask` → tick-drained queue").
FIX: Keep a **tick-drained server queue**: the netty handler enqueues the payload, and a single central queued dispatcher drains it on the server tick (`ARCHITECTURE.md` lines 71–84; "N. Repeated Solutions" in the AE1 1.7.10 audit: "One central queued network dispa...
FAILED: None documented.
VERIFY: Documentation/architecture-level only (`ARCHITECTURE.md`, `API_DELTA.md` §E, `PORTING_LOG.md` D002); no runtime re-test is cited in the audit.
### NET-004 - TE description packets: `getDescriptionPacket` → `S35PacketUpdateTileEntity`
MOD: Extra Utilities 1.2.12; also Applied Energistics 1 (1.8.9), Thermal Expansion, Refined Storage, BuildCraft
ORIG: 1.7.10 (XU); 1.5.2 (TE) / 1.6.4 (AE1) | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — the `getDescriptionPacket`→`S35` mechanism is the 1.8.9 tile-sync path.
CAUSE: 1.8.9 does not have `getUpdateTag`/`handleUpdateTag` (added 1.9+); the fork's tile-description sync is `TileEntity.getDescriptionPacket()` → `S35PacketUpdateTileEntity` and `onDataPacket(...)` → `readFromNBT`. (`_HARVEST_knowledge.md` line 77; AE1 `API_DELTA.m...
FIX: Override `getDescriptionPacket`/`onDataPacket` to ship `writeToNBT`/`readFromNBT`, and call `markBlockForUpdate(pos)` (XU also `markDirty()`) when live state changes: - XU: `getDescriptionPacket`/`onDataPacket` sync full `writeToNBT` (reobf `func_145844_m`/`fu...
FAILED: Relying on chunk-load NBT alone (covers initial placement/reload but not live changes); assuming no packet is needed because the source had none. XU documents that "neith...
VERIFY: XU: `javap` reobf checks that the methods resolve (`func_145844_m`/`func_145839_a`/`func_145841_b`); "User-verified fixed." AE1/BuildCraft: `javap`-level evidence; BuildCraft `TEST...
### NET-005 - GUI energy/tank sync via vanilla `ICrafting.sendProgressBarUpdate` shorts (16-bit truncation)
MOD: Thermal Expansion classic (2.4.6.0 + CoFH Core 1.5.2.5); also archive TE (1.7.10 source)
ORIG: 1.5.2 (classic); 1.7.10 (archive) | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: The 16-bit truncation of the progress-bar channel is a 1.8.9/vanilla fact.
CAUSE: `ICrafting.sendProgressBarUpdate`/`updateProgressBar` transmit `int` data but the network layer (`S31PacketWindowProperty`/S30 in 1.5.2) truncates values to **16-bit** on the wire. So a value ≥ 65536 is corrupted. (archive `SESSION_HANDOFF.md` §6: "S31 progres...
FIX: Split each large value into **low/high 16-bit halves across separate bar indices, capacity first** (so the client never briefly displays a clamped intermediate), and mask/reassemble on the client: - `TileMachineBase.sendGuiNetworkData`: `1=capacity & 0xFFFF`, ...
FAILED: Sending a full capacity/energy value on a single bar (the source 1.5.2 behaviour) — documented as the truncation defect. (archive `SESSION_HANDOFF.md` §6 "S31".)
VERIFY: - Archive: "Harness-verified at 120000 RF" (`ARCHITECTURE.md` `### 13.3`). - Classic: `S6-F3-2` fixed and server-smoke re-run PASS (`asserts_matched=7`, `exceptions=0`); slice 6 GU...
### NET-006 - "`sendUsePacket` dropped" (server runs the same path)
MOD: Extra Utilities 1.2.12
ORIG: 1.7.10 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: No — this is specific to how XU's use path is invoked.
CAUSE: Root cause not established in the documentation. (It is recorded as a documented decision, not as a diagnosed defect.)
FIX: Drop `sendUsePacket` entirely: "the server runs the same path" — the use action already executes on the server, so no packet is sent. The port documents this as a deliberate deletion, classified as an unverified assumption in the audit ("sendUsePacket dropped ...
FAILED: None documented.
VERIFY: Not verified independently; the audit classifies it as an unverified assumption (`extrautilities.md` §O line 300). No test result is cited.
### NET-007 - Off-thread GUI update inside a packet handler → client NPE / disconnect (Mekanism portable teleporter)
MOD: Mekanism (abandoned 1.8.9 branch; source 1.7.10)
ORIG: 1.7.10 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — the "GUI/world work must be on the main thread" rule (same rule as NET-002).
CAUSE: `PacketPortableTeleporter` handles `DATA_RESPONSE` on the **netty thread**. If the reply is processed while the client is inside `displayGuiScreen()` (i.e. `currentScreen` is set but `initGui()` has not yet created the buttons), `GuiTeleporter.updateButtons()`...
FIX: Schedule the GUI update onto the client thread with `Minecraft.getMinecraft().addScheduledTask(...)` in `ClientProxy.handleTeleporterUpdate` (reobfuscated to `Minecraft.func_152344_a`). This removes the race and follows the 1.8.9 rule that no world/GUI work ha...
FAILED: The source (and the initial port) mutated the live `GuiTeleporter` directly from the network handler and read `Minecraft.currentScreen` there — off the main thread.
VERIFY: `PORTING_STATUS.md` P0-7 status "fixed (user-verified)"; `javap` shows the scheduled task in the reobf jar; user re-tested in-game (Mekanism evidence is doc-level, not an evidence ...
### NET-008 - Packet registration order / fresh discriminators (do not reuse legacy numeric ids)
MOD: DartCraft Beta 0.1.20
ORIG: 1.5.2 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — discriminators must be unique per channel/type; register before use.
CAUSE: Discriminators are encoded **globally per channel** (`SimpleNetworkWrapper.java:164`, `packetCodec.addDiscriminator`), and must be unique per message **type**, not per side. The 1.5.2 IDs are not unique per class (ID 0 used twice, ID 40 defined twice).
FIX: - One class per 1.5.2 packet class, each carrying its 1.5.2 numeric `id` as a **payload field** (keeps handler tables and FX numbers verbatim). - Fresh discriminators `0–14` for the 15 classes, all registered in `NetworkHandler.init` (**preInit**, before any u...
FAILED: Reusing the 1.5.2 numeric IDs as discriminators (documented as impossible in DartCraft `M03_FEASIBILITY.md` §3).
VERIFY: Bootstrap smoke: "all 15 discriminator binds registered without collision" (`PORTING_LOG.md` line 87), 34 s, BUILD SUCCESSFUL. Doc claim; the collision bind is logged. The full cli...
### NET-009 - Server→client tile sync: chunk packets carry only `writeToNBT`; `S35` does not re-render
MOD: Refined Storage (1.11.2 → 1.8.9, "TREE B")
ORIG: 1.11.2 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — "chunk packets carry only NBT; S35 does not re-render" is a 1.8.9 fact.
CAUSE: - 1.8.9 chunk packets carry only `writeToNBT` and there is no update-tag mechanism (`getUpdateTag`/`handleUpdateTag` are 1.9+), so the client learns the data only on chunk load. - The S35 handler (`NetHandlerPlayClient.handleUpdateTileEntity`) applies the tile...
FIX: - `TileDiskDrive`/`TileDiskManipulator` persist freshly-computed disk state in `writeToNBT` and read it back in `readFromNBT`, so the chunk packet carries current data. - `TileBase.onDataPacket` calls `markBlockRangeForRenderUpdate` so the S35-applied data act...
FAILED: Assuming the server-side `getNetworkedData`/`writeToNBT` stream reaches the client live; the source's 1.11.2 `DataSerializers`/update-tag path does not exist in 1.8.9.
VERIFY: Each sub-fix is "deployed/hash-verified" with user retest pending (`PORTING_STATUS.md`); the docs do not record a final user pass for the drive disks ("DRIVE DISKS STILL UNCONFIRME...
### NET-010 - Client-only types must not appear in common/packet class signatures or fields
MOD: Mekanism (1.8.9 branch)
ORIG: 1.7.10 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — side-safety of common/packet classes on a dedicated server.
CAUSE: `@ObjectHolder` classes are force-loaded by `ObjectHolderRegistry.findObjectHolders` via `Class.forName(name, true, cl)` during `Loader.preinitializeMods`; any client-only member (field type, `<clinit>`, non-removed method) then throws `NoClassDefFoundError`. ...
FIX: Move client-only code (state mappers, model fields, client model helpers) into the client proxy (`ClientProxy.registerBlockRenders`, `getWalkieTalkieModel`), leaving the common classes free of client-only member types.
FAILED: Leaving `IStateMapper`/`ModelResourceLocation` fields (and `TextureAtlasSprite`/`OBJProperty` types in `PartSidedPipe`/`Gas`/`InfuseType` signatures) in common classes. L...
VERIFY: BUILD_VERIFIED: `0` classes in the jar reference the stale `scala/actors` import after FIX-5; crash reports corroborate P0-1/P0-3/P0-4. FIX-1/FIX-2 are documented fixes; RISK-1 rem...

########## FILE: 06_energy_capabilities_compat.md ##########
### ENERGY-001 - `cofh.api.energy` (RF) missing at runtime because the `api` source set is compile-only
MOD: Mekanism (reference `Mekanism-1.7.10`; working tree `Mekanism-1.8.9`)
ORIG: 1.7.10 (reference); working tree already 1.8.9 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — any port where a mod's own classes implement/require a third-party API at runtime must not rely on the FG `api` source set to ship it.
CAUSE: ForgeGradle 2.1's `api` source set output is **not on the runtime classpath and not in the jar**. Mekanism's tile base interfaces extend `cofh.api.energy.IEnergyHandler` unconditionally, so the RF API is required at runtime (unlike the optional BuildCraft/IC2 ...
FIX: Create a dedicated `cofhapi` source set (`src/cofh/java`), visible to both `api` and `main` compile classpaths and packed into `jar` (hence reobfuscated and shipped like upstream's `src/main/java` copy). Documented build snippet (`PORTING_LOG.md` §BUILD-3): ``...
FAILED: Documented as the two sides of the `BUILD-3` problem: (a) leaving `cofh.api.energy` only in `src/main/java` while `api` stubs needed it (compile failure), and (b) putting...
VERIFY: Documented as: dedicated server "loads past all `TileEntity*`/`IEnergyWrapper` loads (no `NoClassDefFoundError`)"; `PORTING_STATUS.md` "Verification ledger" records `Done (2.200s)!...
### ENERGY-002 - Forge Energy (`net.minecraftforge.energy.*` / `CapabilityEnergy`) does not exist in 1.8.9
MOD: Actually Additions (1.11.2 authoritative); also Refined Storage (1.11.2 and 1.9.4); Extra Utilities; Thermal Expansion
ORIG: 1.11.2 (AA, RS-B), 1.9.4 (RS-A), 1.7.10 (EU, TE-B), 1.5... | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Ports that backported from MC 1.9+ and used Forge Energy must substitute; RF API or a mod-local energy model are the documented options.
CAUSE: Forge Energy (the `net.minecraftforge.energy` capability package) was introduced in 1.9; it is not present in 1.8.9. AA `API_DELTA.md` §5: "`net.minecraftforge.energy.IEnergyStorage` + `CapabilityEnergy.ENERGY` | **NO EQUIV** (Forge Energy arrived in 1.9)". RS...
FIX: Substitute the vendored CoFH **RedstoneFlux 1.8** API as the energy abstraction: - AA `API_DELTA.md` §5 / `ARCHITECTURE.md` §"Adaptation decisions (forced by 1.8.9)" item 2: "The vendored `cofh.api.energy.IEnergyStorage` is the storage abstraction"; `CustomEne...
FAILED: "None documented." (The docs record the absent-API fact and prescribe substitutions directly; they do not narrate a failed attempt to use Forge Energy.)
VERIFY: - RS-B: `API_DELTA.md` §"Gate" `[x] No P0/P1 API unmapped at class level (all 206 imports resolved)`; builds GREEN and Prism-deployed per `PORTING_STATUS.md` (BUILD_VERIFIED + depl...
### ENERGY-003 - Cross-mod RF-API classpath clash removes `EnergyStorage.setCapacity(int)`
MOD: Refined Storage (Tree B, source 1.11.2 → 1.8.9); interacting mod: Actually Additions (1.8.9)
ORIG: 1.11.2 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — when two mods embed different versions of the same API package and classpath order decides the winner, a mod must not subclass or call version-specific concrete met...
CAUSE: "In 1.8.9 ActuallyAdditions ships NEWER cofh RF API (1.8.9R1.2.0B1, wins classpath alphabetically) which REMOVED setCapacity(int) that our embedded RF (1.7.10R1.0.2) has" (RS-B `PORTING_STATUS.md` §"RF SKEW FIX"). Because all mods load through one classloader,...
FIX: Decouple the mod's storage class from the cofh base entirely: - RS-B: "EnergyStorageAdv no longer extends cofh EnergyStorage at all — own fields, same CoFH math, zero cofh references (no RF version can break it); RF interop stays via the stable IEnergyHandler/...
FAILED: - RS-B embedded RF `1.7.10R1.0.2` while relying on `EnergyStorage.setCapacity(int)` (the method the newer winner removed). Recorded as the trigger. - TE-B `FIX_SUMMARY.md...
VERIFY: - RS-B: builds GREEN, RF-skew jar SHA256 `4166EF534DF2CD102C03C54661C53FA5B423D0302648965BE8A93BF31F5AFC14` hash-verified, "Prism jar 0 hits twice"; "Awaiting user retest" (BUILD_V...
### ENERGY-004 - RF interface hierarchy inversion makes `instanceof IEnergyReceiver` false
MOD: Refined Storage (Tree B)
ORIG: 1.11.2 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: When an API's type hierarchy differs between versions and another mod may supply a
CAUSE: "hierarchy inversion between embedded RF 1.7.10R1.0.2 (`IEnergyHandler extends Provider+Receiver`) and AA's 1.8.9R1.2.0B1 which wins the classpath (Handler extends only Connection; Receiver/Provider extend Handler). Our tiles declared only `IEnergyHandler`, so...
FIX: "TileController + TilePortableGrid now declare `IEnergyHandler`, `IEnergyReceiver` AND `IEnergyProvider` (all 5 methods already present; compiles against old, links against new)" (`PORTING_STATUS.md` §"RF SINK FIX"). `IEnergyContainerItem` was found identical ...
FAILED: Declaring only `IEnergyHandler` and assuming it is a supertype of both `IEnergyReceiver` and `IEnergyProvider` (true in the embedded 1.7.10R1.0.2 copy, false in the winni...
VERIFY: Build GREEN; jar SHA256 `055D4833B6F2F417EDEDA0E5B20CB318FDC5DE34ED25D81CEAB125663511D815`, hash-verified; "Awaiting user retest (AA generator/cable into controller)" — i.e. intero...
### ENERGY-005 - Reflection fallback for energy fields silently fails with `getField()` on protected fields (WORKAROUND)
MOD: Thermal Expansion (Copy B, archive; source 1.7.10R4.1.5)
ORIG: 1.7.10 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: The `getField()` vs `getDeclaredField()` distinction is general Java reflection behavior.
CAUSE: Two problems in `TileMachineBase.applyClientEnergy()` (`FIX_SUMMARY.md` §"Root Cause"): 1. The CoFH API version in use did not include `setCapacity(int)` → `NoSuchMethodError`. 2. The reflection fallback used `getField()`, "which only finds **public** fields, ...
FIX: Per `FIX_SUMMARY.md` §"Fix Applied" (workaround): - Add try-catch for `NoSuchMethodError` on `energyStorage.setCapacity(capacity)`. - Add reflection fallback `reflectSetField(energyStorage, "capacity", capacity)`. - Same for `energyStorage.setEnergyStored(ener...
FAILED: The `getField()`-based reflection fallback (silently fails on protected fields). This is a documented failed approach and is **labelled a workaround** because it is a ref...
VERIFY: `FIX_SUMMARY.md` §"Verification": "`gradlew build` — BUILD SUCCESSFUL (31.4 secs)"; "Jar deployed to PrismLauncher instance"; "User confirmed: 'it worked' — GUI energy display now ...
### ENERGY-006 - Energy NBT restored before capacity → clamp-on-load data loss
MOD: Actually Additions (1.11.2); also Thermal Expansion (Copy B)
ORIG: 1.11.2 (AA); 1.7.10 (TE-B) | TARGET: 1.8.9
UNIV: Any energy storage persisted to NBT should restore capacity before energy to avoid clamp-on-load loss.
CAUSE: If stored energy is applied before the storage's capacity/max level is restored, the value is clamped to a smaller (e.g. default) capacity. AA `ARCHITECTURE.md` item 2 states the required ordering: `CustomEnergyStorage` "re-applies saved energy *after* level r...
FIX: Re-apply saved energy after the capacity/level is restored: - AA `ARCHITECTURE.md` item 2 (as above). - TE-B `PORTING_STATUS.md` §"6. Resolved bugs" lists it as resolved.
FAILED: "None documented." (The docs state the correct ordering/guard; no specific failed code path is quoted.)
VERIFY: - AA: documented as adaptation decision (design commitment), not shown runtime-tested. - TE-B: listed resolved in `PORTING_STATUS.md` §6 (no dedicated test quoted under that headin...
### ENERGY-007 - Capability API: present but item-handler capability is not attached to players
MOD: Refined Storage (Tree B); cross-reference Baubles (1.8.9)
ORIG: 1.11.2 (RS-B) | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Do not assume a registered capability is attached to a given object; verify per-object.
CAUSE: The capability API **is** present in 1.8.9 (RS-B `API_DELTA.md` §"C1": "forge.common.capabilities.* | same | CapabilityManager/@CapabilityInject/ICapabilityProvider all present"; Baubles `PORTING_LOG.md` §"Pre-verified for M2": "`CapabilityManager.register(Cla...
FIX: Wrap the player inventory explicitly: "Fixed in ItemGridHandler + ItemGridHandlerPortable by wrapping explicitly: `new PlayerMainInvWrapper(player.inventory)`" (`PORTING_STATUS.md` §"GRID SHIFT-PULL FIX 2026-10-08"). The push path never used capabilities and w...
FAILED: Reading the player inventory through `player.getCapability(ITEM_HANDLER_CAPABILITY)` and assuming it returns a handler (as in 1.11+). Also, the initial blanket label of t...
VERIFY: RS-B: build GREEN, jar SHA256 `361E7325C0A0ACAB1F23CDDDD4179C67CFFE1746E1EE3FDF5F721B8D2BF7B710`, hash-verified; "Awaiting user retest (grid shift-click both directions)" (BUILD_VE...
### ENERGY-008 - RF API 1.8 embedded/vendored under LGPLv3 (attribution kept)
MOD: Refined Storage (both trees); Extra Utilities; Mekanism; Thermal Expansion (Copy B)
ORIG: varied (1.9.4/1.11.2/1.7.10) | TARGET: 1.8.9
UNIV: Yes — when an API must be shipped, vendor a license-compatible copy and preserve
CAUSE: Vendoring was chosen deliberately as the documented dependency strategy for the RF API, because it is required at runtime for cross-mod energy interop and no 1.8.9 RF dependency was guaranteed present. This is a design choice, not a defect; root cause of the *...
FIX: Embed the `cofh.api.energy` 1.8 package and keep LGPLv3 attribution: - RS-B `DEPENDENCIES.md`: "RedstoneFlux API 1.8 (`cofh.api.energy`, 12 files) | EMBEDDED (api package only). License: LGPLv3 … attribution kept." - RS-A `DEPENDENCIES.md`: "Runtime: RF API ve...
FAILED: "None documented." (Docs record the vendoring decision and license; they do not narrate a failed alternative.)
VERIFY: Documentation-level dependency/license record; no license-scan test is quoted. Builds are BUILD_VERIFIED in the respective trees; Mekanism's jar verification is an explicit gate.
### ENERGY-009 - Shaded BuildCraft API namespace preserved for cross-mod interface identity
MOD: Thermal Expansion (Copy A, "thermal expansion classic"; source 1.5.2 + CoFH Core 1.5.2.5)
ORIG: 1.5.2 (Forge 7.8.1.738 era) | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: To interoperate at the interface level with another mod's API, use that API's real FQN
CAUSE: The 1.5.2 energy API was a shaded BuildCraft API subset (`buildcraft.api.power.*`). To keep MJ interface identity with the 1.8.9 BuildCraft port, the types must resolve to the same class objects in all mods.
FIX: Ship the subset under the **real** `buildcraft.api` namespace, copied verbatim from the 1.8.9 BuildCraft port: `buildcraft.api.power.{IPowerReceptor,IPowerProvider,PowerProvider}` + `buildcraft.api.core.SafeTimeTracker` + `buildcraft.api.transport.IPipeConnect...
FAILED: The earlier worry that shipping a second copy would "collide" was documented and then recorded as **unfounded**. TE-A `PORTING_LOG.md` `S1-D1` kept a local namespace "ins...
VERIFY: TE-A `evidence/mj_compat_smoke_summary.txt` `MJ_COMPAT_PASS=True` (server-side smoke assertion); `PORTING_STATUS.md` §Completed notes the MJ interop evidence. TE-A `TEST_MATRIX.md`...
### ENERGY-010 - `EnergyStorageAdv`: a decoupled local energy-storage subclass
MOD: Refined Storage (Tree B); Actually Additions (pattern); Thermal Expansion (Copy B)
ORIG: 1.11.2 (RS-B / AA); 1.7.10 (TE-B) | TARGET: 1.8.9
UNIV: Where a required API base class is version-unstable, prefer an own base with identical
CAUSE: No Forge Energy in 1.8.9 (ENERGY-002), and the cofh `EnergyStorage` concrete class varies across RF API versions (ENERGY-003). A stable local storage base is therefore required.
FIX: Define a local `EnergyStorageAdv` that does not extend cofh `EnergyStorage`: - RS-B `ARCHITECTURE.md` §3 / `PORTING_STATUS.md` §"RF SKEW FIX": "`energy.EnergyStorageAdv` (same capacity/transfer math, same "Energy" NBT)"; "no longer extends cofh EnergyStorage a...
FAILED: Subclassing the cofh `EnergyStorage` base directly (broke under the newer RF copy; see ENERGY-003). The AE/TE reflection workaround (ENERGY-005) is a documented alternati...
VERIFY: - RS-B: build GREEN + deploy hash; retest pending. - AA: design commitment; baseline build/server-smoke evidence (r27). - TE-B: `FIX_SUMMARY.md` BUILD SUCCESSFUL + user "it worked"...
### COMPAT-001 - ForgeMultipart → MCMultiPart migration leaves a stale auto-download
MOD: Mekanism (working tree `Mekanism-1.8.9`)
ORIG: 1.7.10 (reference); working tree 1.8.9 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Remove/repair stale dependency descriptors after a library migration; an unresolved
CAUSE: 1.8.9 Mekanism uses **MCMultiPart**, not ForgeMultipart; the stale ForgeMultipart descriptor was a 1.7.10 leftover. "`FEATURE_LEDGER.md` intro: 'with a partially-migrated multipart layer (ForgeMultipart → MCMultiPart).'" The `[:]` came from an undefined `fmp_v...
FIX: "deleted `etc/core/dependancies.info` so `DepLoader.load()` finds no deps"; verified "jar contains no `dependancies.info`; server boots" (`PORTING_LOG.md` §FIX-4).
FAILED: Leaving `etc/core/dependancies.info` in the core jar so DepLoader attempts the stale download.
VERIFY: "jar contains no `dependancies.info`; server boots" (`PORTING_LOG.md` §FIX-4); BUILD_VERIFIED + server boot. The audit flags a documentation-level defect about the asset linter els...
### COMPAT-002 - StorageDrawers API vendored (and a DROP→restore reversal)
MOD: Refined Storage (Tree A source 0.7.19; Tree B source 1.11.2)
ORIG: 1.9.4 (Tree A); 1.11.2 (Tree B) | TARGET: 1.8.9
UNIV: Vendoring a third-party API enables compile-time integration while keeping a generic
CAUSE: The integration source (`DrawerStorage` + drawer branches) depends on the third-party `com.jaquadro` StorageDrawers API. The initial plan dropped integrations; a later user reversal restored it.
FIX: Vendor the API from source and restore the drawer branches (Tree A M09): - RS-A `PORTING_LOG.md` §M09: "Ported: full vendored `com.jaquadro` API tree (51/51 files, zero 1.9-only imports …), `DrawerStorage` verbatim, drawer/group branches restored in `TileExter...
FAILED: - Tree B documented dropping: "StorageDrawers bundled API (42) | com/jaquadro/** | — | drop | Third-party API bundle; jar manifest must exclude. License check: folder has...
VERIFY: Tree A M09: build GREEN offline, jar SHA256 `D5B71F58EA258D0CC8A0687C8FF32EEEC202226A448582800B677A8BEC5B9D53`, Prism copy hash matches; "Gameplay test with the real mod is the fin...
### COMPAT-003 - MFR DeepStorageUnit integration excluded (user decision)
MOD: Refined Storage (both trees)
ORIG: 1.9.4 (Tree A); 1.11.2 (Tree B) | TARGET: 1.8.9
UNIV: Deliberate integration exclusions should be documented with a compile/run-without path.
CAUSE: User decision to exclude it. RS-A `PORTING_STATUS.md`: "Excluded: MFR DeepStorageUnit only (user)." RS-A `DEPENDENCIES.md`: "EXCLUDED per user decision: MFR DeepStorageUnit API (`DeepStorageUnitStorage`). Features compile/run without those mods; no detection n...
FIX: Exclude the deep-storage adapter; rely on the generic storage path. "Features compile/run without those mods; no detection needed" (RS-A `DEPENDENCIES.md`).
FAILED: "None documented." (A deliberate exclusion, not a failed attempt.)
VERIFY: RS-A parity audit documents the exclusion; build GREEN + Prism hash (per PORTING_LOG milestones). No runtime test with MFR is quoted (it is excluded).
### COMPAT-004 - JEI soft-dependency integration (plugin/categories; DROP then restored)
MOD: Refined Storage (both trees); Also Actually Additions, Thermal Expansion, JEI itself
ORIG: 1.9.4/1.11.2 (RS); 1.11.2 (AA); 1.10.2 (JEI); 1.7.10 (T... | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: For soft integrations, guard class loading behind `Loader.isModLoaded` and keep the
CAUSE: JEI 1.8.9 is plugin-based (`@JEIPlugin`, `IModPlugin`, `IItemBlacklist` — DartCraft `M12_FEASIBILITY.md` §1) and its 2.28 API shape differs from later JEI. Documented deltas: - RS-A `PORTING_LOG.md` §M07: "dropped `IRecipeHandler.getRecipeCategoryUid(recipe)` ...
FIX: Soft-dependency with lazy guards, pinned JEI 2.28, never bundled: - AA `DEPENDENCIES.md` JEI row: "**soft**, `deobfCompile`; plugin class is only referenced from `ClientProxy`/`JEIPlugin` behind `Loader.isModLoaded("JEI")`"; "without JEI the mod loads and play...
FAILED: - The initial DROP decision: RS-A `PORTING_LOG.md` header "DROP JEI/StorageDrawers/MFR integrations for initial port"; RS-B `STATE.md` §"User decisions (2026-10-05)": "In...
VERIFY: - RS-A: M07 build GREEN offline, jar SHA256 `11DF3A0227BFC2BDF9CF2D1C4A88F380CBEF8BD0DF906843D0CC21D86B156F8E`, Prism copy hash matches; "awaiting gameplay test". Jar "contains onl...
### COMPAT-005 - Tesla / MCMultiPart / OpenComputers / CommonCapabilities drop decisions
MOD: Refined Storage (Tree B); Actually Additions; DartCraft
ORIG: 1.11.2 (RS-B, AA); 1.5.2 (DartCraft) | TARGET: 1.8.9
UNIV: Confirm API availability for the target version before planning an integration; drop or
CAUSE: Documented availability facts: - RS-B `DEPENDENCIES.md`: "Tesla 1.3.0 | deobfCompile | DROPPED (user decision)"; "MCMultiPart 2.0 | deobfCompile | DROPPED (user decision)"; "OpenComputers 1.7 | api | DROPPED (user decision)"; "CraftingTweaks | hook only | DROP...
FIX: Drop the unavailable integrations and remove bridges/hooks: - RS-B `FEATURE_LEDGER.md` L7.2: "Tesla (4) … Remove bridges + TileController/item hooks"; L7.3: "MCMP (4) + OC (5) … Remove addon/driver/cable part". RS-B `PORTING_STATUS.md` §"Completed" confirms th...
FAILED: RS-B `ASSUMPTIONS.md` §"Open blocking questions" item 7 kept this open rather than resolved: "7. Integrations for 1.8.9: JEI / Tesla / MCMultiPart / OpenComputers — keep ...
VERIFY: RS-B: builds GREEN, "1.11-ism sweep: 0 live hits (NonNullList→RSUtils shim, ClickType/ICL/Tesla→DEVIATION comments)" (`STATE.md` §Slices 3+4a+4b evidence). AA: baseline build green...
### COMPAT-006 - `isModLoaded` + guarded integration stubs (reflection / no-op)
MOD: Actually Additions; DartCraft; lp-tinkers-ae1 (integrations); Thermal Expansion (Copy B)
ORIG: 1.11.2 (AA); 1.5.2 (DartCraft); varied | TARGET: 1.8.9
UNIV: Optional integrations should be detected at runtime and isolated in compat classes; never
CAUSE: "most 1.5.2 compat mods are **not present for 1.8.9 at compile time or in the test instance**, so most of `integration/*` can only ship as guarded reflection/no-op stubs" (DartCraft `M12_FEASIBILITY.md` top matter). lp-tinkers-ae1 records: "Coremod/optional in...
FIX: Guard every optional integration with `Loader.isModLoaded(...)` (ANDed with a per-module config flag) and keep bodies reflective/no-op and try-caught: - DartCraft `M12_FEASIBILITY.md`: a `bluedart.compat` package, "one class per 1.5.2 `integration/*` file … ea...
FAILED: DartCraft's BC integration initially registered tile classes that referenced BuildCraft types directly, causing `NoClassDefFoundError: TileForceEngineBC` when BC was abse...
VERIFY: Reflection-based compat bodies are documented as "assumed to keep working across compat-mod versions" — a risk, not verified (DartCraft `M12_FEASIBILITY.md` §10 "reflection drift")...
### COMPAT-007 - Bundled/embedded third-party APIs (Mantle, `baubles.api`, IC2 API, InvTweaks, RF)
MOD: Tinkers Construct (Mantle); IC2 Classic (`baubles.api`, CraftGuide API); Actually Additions (InvTweaks, RF); Extra Utilities (RF);...
ORIG: varied (1.7.10, 1.11.2, 1.5.2) | TARGET: 1.8.9
UNIV: Embedding is a valid offline/standalone strategy when an API is unavailable as a
CAUSE: Documented examples: - Tinkers Construct: Mantle source embedded (63 `.java`) because "Local Maven (required wiring …)" and the standalone build needed it; `BACKPORT_STATUS.md` §"Mantle embedding". - IC2 Classic: "`baubles.api` and CraftGuide API bundled insid...
FIX: Embed the API source/classes and build standalone: - Tinkers/Mantle: "Mantle embedding completed; standalone build; GitHub publish"; "Mantle embedded as source (no Maven dependency), single `@Mod`-per-class load from one jar" (lp-tinkers-ae1 §K). - AA: vendore...
FAILED: "None documented." (Vendoring is a documented deliberate choice; Tinkers' earlier Maven-dependency wiring is described as "SUPERSEDED" by the embedding.)
VERIFY: - Tinkers: "Mantle embedding completed; standalone build; GitHub publish" (lp-tinkers-ae1 §K). The audit notes an unresolved contradiction: `BACKPORT_STATUS.md` §Investigation says...
### COMPAT-008 - Cross-mod RF-API classpath clash as an integration hazard
MOD: Refined Storage (Tree B) vs Actually Additions (integration-level view)
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: Yes — whenever multiple mods embed different versions of the same API package.
CAUSE: "all mods load through one `ModClassLoader`, so an FQN resolves to a single class object — the first copy on the class path wins" (TE-A `API_DELTA.md` §"Energy", corroborated by RS-B observations). Because the two embedded RF copies are different versions (`1....
FIX: 
FAILED: Embedding RF and then subclassing/calling version-specific concrete members (`EnergyStorage.setCapacity(int)`) or relying on a version-specific interface hierarchy (`IEne...
VERIFY: - RS-B: RF skew jar and RF sink jar both hash-verified/deployed; retests documented as pending. - TE-A: `MJ_COMPAT_PASS=True` server smoke for the BuildCraft/MJ analog. These are b...
### COMPAT-009 - Multipart parts and integration hooks intentionally omitted (Extra Utilities)
MOD: Extra Utilities (1.7.10 decompiled → `extrautilities-1.8.9`)
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: Document intentional exclusions and keep the dependency surface minimal; keep the
CAUSE: Per `DEPENDENCIES.md`: "All source `after:`/`before:` entries (ForgeMultipart, Baubles, ThermalFoundation, EE3, TConstruct) intentionally excluded — isolated scope per user decision (M4 RF embedding is the single user-ordered exception)." The multipart parts a...
FIX: Isolate scope: `required-after:Forge@[11.15.1.2318,)` only, plus the embedded RF API (not a required mod). Omit the ForgeMultipart parts and the Baubles/EE3/TCon/Thaumcraft shims.
FAILED: "None documented." (Deliberate scope exclusion.)
VERIFY: No dedicated test for the omitted parts (they are absent). Build/deploy status per `PORTING_LOG.md`/`PORTING_STATUS.md`; the audit records a three-way verification contradiction fo...

########## FILE: 07_tileentity_worlddata.md ##########
### TE-001 - Duplicate TileEntity id crash on registration
MOD: Mekanism (`Mekanism-1.7.10` → `Mekanism-1.8.9` continuation branch)
ORIG: 1.7.10 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — a duplicate TE registry id is a hard crash on any side that registers both lists.
CAUSE: Both TEs were registered in **two** places: `Mekanism.addEntities()` (lines 1196–1197) and `CommonProxy.registerSpecialTileEntities()` (lines 170–171). `Forge`'s `GameRegistry.registerTileEntity` rejects a duplicate id. On the client it was hidden because `Cli...
FIX: Removed the two duplicate lines from `CommonProxy.registerSpecialTileEntities()` (registration remains in `Mekanism.addEntities()`), with a `// FIX:` comment.
FAILED: None documented.
VERIFY: Documented as fixed: "server reaches `Done (…)`; no duplicate-id error" (`PORTING_LOG.md` FIX-3 "Test"). Corroborating crash report `mekanism/Mekanism-1.8.9/run/crash-reports/crash...
### TE-002 - `shouldRefresh` identity-property rule (state-only block change)
MOD: Mekanism; also applicable to Friendly Chests (private 1.12.2→1.8.9 backport)
ORIG: 1.7.10 (Mekanism); 1.12.2 (Friendly Chests) | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — the "state change, not block change" case applies to any TE whose type/identity is a blockstate property.
CAUSE: The port had overridden `TileEntityContainerBlock.shouldRefresh` to `oldState.getBlock() != newState.getBlock()`. An upgrade changes a property of the same block, so the comparison returns false and the client never drops/recreates its TE.
FIX: `shouldRefresh` also returns true when a **stored identity property** changes — comparing every property **except `facing`/`active`/`recipe`** (which are supplied by `Block#getActualState` and never stored). Additionally, the same `TileEntityMessage` sync that...
FAILED: - The over-broad `oldState.getBlock() != newState.getBlock()` test itself (the documented wrong approach for this case).
VERIFY: Mekanism FIX-8 "Test": "rebuild; user re-tests placing a machine + Factory Installer." `PORTING_STATUS.md` marks P0-8 "fixed (user-verified)". **RUNTIME (user-reported, per documen...
### TE-003 - `isGlobalRenderer()` does not exist; TESR frustum culling
MOD: Actually Additions (`ActuallyAdditions-1.8.9`, base r26; reference 1.11.2 r110)
ORIG: 1.11.2 (behavioural authority) / 1.7.10 (fork lineage) | TARGET: 1.8.9
UNIV: Partial — applies to any effect that must render independent of TE frustum membership.
CAUSE: `isGlobalRenderer()` does **not exist in 1.8.9**, so a TESR is frustum-culled: it only runs while its TE's chunk is inside the view frustum. The beam was drawn only from the *first* endpoint, so it vanished when that endpoint left the screen. The source expect...
FIX: Replaced the TESR with a `RenderWorldLastEvent` handler (`mod/event/RenderLaserEvent`) that walks the client connection handler once per frame, requires both endpoints to be loaded relays, skips pairs whose midpoint is beyond 64 blocks, and draws with the same...
FAILED: - **First attempt (failed, documented):** a per-endpoint TESR (`RenderLaserRelay` + `AssetUtil#renderLaser`, registered in `ClientProxy.init` via `ClientRegistry.bindTile...
VERIFY: `## SLICE 2b` "Verified": compile clean, build green, jar verified, asset lint 0 errors, deployed r31. The audit lists client-visual status as UNVERIFIED-CLIENT (STATE.md gate 0c) ...
### TE-004 - TE data sync to client via description packet (`getDescriptionPacket` → `S35PacketUpdateTileEntity`)
MOD: Extra Utilities (`extrautilities-1.8.9`); also Refined Storage (porting project), Actually Additions
ORIG: 1.7.10 (Extra Utilities); 1.11.2 (Refined Storage) | TARGET: 1.8.9
UNIV: Yes — "apply data" ≠ "re-render" is a general 1.8.9 trap.
CAUSE: Extra Utilities: neither source nor port had sync packets, so the client `TileEntityEnchantedSpike.getEnchantmentTagList()` returned null. Refined Storage: 1.8.9's S35 handler (`NetHandlerPlayClient.handleUpdateTileEntity`) applies tile data but **never marks ...
FIX: Extra Utilities: `getDescriptionPacket`/`onDataPacket` sync the full `writeToNBT` (reobf `func_145844_m`/`func_145839_a`/`func_145841_b`); `onBlockPlacedBy` calls `markDirty()` + `markBlockForUpdate(pos)` after storing the data. Refined Storage: `TileBase.onDa...
FAILED: None documented for the description-packet path itself.
VERIFY: Extra Utilities: "User-verified fixed" for enchanted pick NBT (M3l). Refined Storage: "Redeployed … Prism jar 0 hits twice"; the fix was committed (`74194a5`) with "user-verified i...
### TE-005 - 1.8.9 chunk packets carry only `writeToNBT`; no update-tag mechanism
MOD: Refined Storage (`refined storage porting project`, 1.11.2 source)
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: Yes — "client-visible state must be in the NBT carried by chunk data."
CAUSE: 1.11 `TileBase.getUpdateTag` embeds update data and vanilla sends update tags on **chunk load**, so clients always learn disk-state. On 1.8.9, **chunk packets carry only `writeToNBT`** (no disk-state there) and 1.8.9 **has no update-tag mechanism**, so the cli...
FIX: `TileDiskDrive`/`TileDiskManipulator` now persist freshly-computed disk-state in `write()` and read it back in `read()`, **hasKey-guarded** so pre-fix saves keep `NONE` instead of misreading absent keys as `NORMAL`.
FAILED: None documented (the misdiagnoses around it — E/W orientation swap — were separate and reverted).
VERIFY: "Redeployed SHA256 79F2F6EA… (1,571,303 bytes, hash-verified, Prism jar 0 hits twice …)." Doc note for existing worlds: "chunks saved pre-fix lack the keys (guarded → NONE), so rem...
### TE-006 - `hasWorldObj()` replaces `hasWorld()`; `getLockableContainer` replaces `getContainer`
MOD: Friendly Chests (private 1.12.2 → 1.8.9 backport)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: Yes as API-rename facts for a 1.8.9 target.
CAUSE: Vanilla API rename/re-shape between the 1.12.2 source and 1.8.9 (documented as 1.8.9 API deltas, not a bug).
FIX: Use `TileEntity.hasWorldObj()` in place of `hasWorld()`; use `getLockableContainer(World, BlockPos)` in place of `getContainer(...)` (the 1.8.9 form also has no `allowBlocking` parameter).
FAILED: None documented.
VERIFY: Documented as compile-fix items ("43 compile errors, all in predicted 1.8.9-gap spots"). Friendly Chests `PORT_STATUS.md` claims user-verified in-game; audit notes its own status i...
### TE-007 - `World.getWorldTime()` vs `World.getTotalWorldTime()`
MOD: BuildCraft (1.5.2 → 1.8.9); also LogisticsPipes (plan), and stated generally
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: Yes.
CAUSE: `World.getWorldTime()` is **time-of-day** (wraps/resets at day boundaries, changes with `/time`), whereas `World.getTotalWorldTime()` is **monotonic**. Using the former for elapsed-time intervals breaks at wrap points and under time manipulation.
FIX: Use `getTotalWorldTime()` for intervals/timers. BuildCraft migrated `SafeTimeTracker`, the pump scan, and `PipeTransportPower.step()` to it.
FAILED: - Using `getWorldTime()` for interval math (the documented wrong approach, repeated in three places).
VERIFY: BuildCraft audit lists it among "fixed port defects"; LP tree had **no implementation** (plan/verification only). **The LP claim is doc/plan-level, not BUILD_VERIFIED.**
### TE-008 - `getEffectiveSide()` single-player fix (physical vs logical side)
MOD: Applied Energistics 1 (AE1) 1.8.9 port
ORIG: 1.5.2 | TARGET: 1.8.9 (the `AE-1.8.9` tree; a separate AE1 1.6.4→1.7.10...
UNIV: Yes.
CAUSE: `FMLCommonHandler.getSide()` returns the **physical** side. On an integrated server the physical side is CLIENT, so server-only logic gated on the physical side did not run. The correct test in single-player is the **thread-based** `getEffectiveSide()`.
FIX: Use `getEffectiveSide()` (thread-based) where single-player correctness matters.
FAILED: - Gating on `FMLCommonHandler.getSide()` (physical side) — the documented wrong approach.
VERIFY: Documented as "Root-cause fix 3b-4"; audit lists it under "Previously Solved Problems". The audit's own caveat: server-only tests passing while single-player was broken is the less...
### TE-009 - Chunk-loading recursion and the `chunkExists` guard
MOD: Applied Energistics 1 (AE1, 1.6.4→1.7.10 port) and IC2 Classic (`porting ic2c to 1.8.9 project`, 1.10.2→1.8.9)
ORIG: 1.6.4 (AE1); 1.10.2 (IC2C) | TARGET: 1.7.10 (AE1); 1.8.9 (IC2C)
UNIV: Yes as a recursion-guard pattern.
CAUSE: Neighbour probing during `validate()` caused chunks to be loaded, which triggered further neighbour probing/loading, recursing without bound.
FIX: Guard neighbour chunk loads with `ChunkProvider.chunkExists` (plus a lazy rebuild) before probing. AE1's fix: "guard with `ChunkProvider.chunkExists` + lazy rebuild."
FAILED: None documented for the guard itself.
VERIFY: AE1: client fix 3-3 recorded in `PORTING_LOG.md`; evidence `clientfix3-3_build.txt` and a post-fix smoke PASS (`smoke-20261204-170402.txt`, sha `d56e03a7…`). IC2C: listed under `PO...
### TE-010 - NBT save/load format changes and `ItemStack` id as a registry-name String
MOD: Applied Energistics 1 (1.5.2→1.8.9); Refined Storage (porting project)
ORIG: 1.5.2; 1.11.2 | TARGET: 1.8.9
UNIV: Partial.
CAUSE: 1.8.9 replaced numeric item ids with registry names in NBT; Refined Storage lacked a place to persist derived state because 1.8.9 has no update-tag.
FIX: AE1: accept SAVE_COMPAT = no (audit statement: the 1.8.9 item-id-in-NBT change makes cross-version saves incompatible); state this explicitly. Refined Storage: persist derived state in `write()` and restore in `read()`, `hasKey`-guarded.
FAILED: None documented.
VERIFY: AE1-189: API_DELTA §11 statement; audit lists SAVE_COMPAT = no in its API facts. Refined Storage: hash-verified deploy. **Doc/API-level** for AE1; **BUILD_VERIFIED/deployed** for R...
### TE-011 - Tile persistence of contents on pickup (container retriable contents)
MOD: Extra Utilities (`extrautilities-1.8.9`); also OpenBlocks (Tank; private port)
ORIG: 1.7.10 (Extra Utilities); 1.12.2 (OpenBlocks) | TARGET: 1.8.9
UNIV: Yes as a class of problem ("contents must survive block break/pickup").
CAUSE: OpenBlocks: forensics "PROVED the 1.8.9 break path (harvestBlock → dropBlockAsItem → dropBlockAsItemWithChance → getDrops, all VERIFIED via javap -c, including the TE-alive ordering) DOES call our NBT-aware getDrops, so the empty drop means the world TE lookup...
FIX: - Extra Utilities drum: "a stick (or sneak-wrench) … drops the drum (contents preserved) and removes it"; contents stored in NBT `tank` (+ `capacity`); the item stores fluid in the stack via a Forge `ItemFluidContainer` slave; `getDrops`/`removedByPlayer`/ `ha...
FAILED: None documented beyond the failing default.
VERIFY: Extra Utilities M15: "In-game verification (user-verified 2026-11-27, all pass): both drums render + craft, fill/empty with buckets, pipes/IFluidHandler in/out, comparator levels, ...
### TE-012 - TE registration names/ids and registry-name preservation
MOD: Mekanism, Applied Energistics 1, Extra Utilities, Friendly Chests
ORIG: 1.7.10 / 1.5.2 / 1.6.4 / 1.12.2 | TARGET: 1.8.9
UNIV: Yes.
CAUSE: Not a single defect; documented as a design/identity requirement: keep registry names, TE id strings, NBT keys, config keys, unlocalized names identical to the source; register every base TE.
FIX: - Mekanism: removed the duplicate but "Preserves registry names." - AE1: "Keep `appeng.*` packages, class names, **TE registry strings**, NBT keys, config keys, unlocalized names, and the `AE` channel; renames only when forced, each logged." Registration via `...
FAILED: - Registering the same TE twice (Mekanism P0-4, see TE-001). - Forgetting a base TE registration (IC2, see TE-020).
VERIFY: Mekanism FIX-3: server reaches `Done`; names preserved. AE1: identity policy recorded in `ARCHITECTURE.md`; partial server-verified slice. Extra Utilities: build GREEN + registry e...
### TE-013 - `getStateFromMeta`/`getMetaFromState` and metadata preservation
MOD: Actually Additions (1.11.2→1.8.9); Thermal Expansion (1.7.10→1.8.9); Friendly Chests
ORIG: 1.11.2; 1.7.10; 1.12.2 | TARGET: 1.8.9
UNIV: Yes.
CAUSE: Thermal Expansion B-INV: a non-bijective `getMetaFromState`. Friendly Chests: `isChestAt` read `tile.getBlockMetadata()`, which on the client is **render-stripped** (TYPE bits removed).
FIX: - Thermal Expansion: fixed with a **bijective 0–7 mapping**. - Actually Additions: keep `PropertyInteger meta` scheme; encode 1.11.2 multi-property states into meta; `BlockBase` uses `PropertyInteger meta`, `getStateFromMeta`/ `getMetaFromState`. - Friendly Ch...
FAILED: - Returning a constant from `getMetaFromState` (collapses states → chunk corruption). - Reading `getBlockMetadata()` on the client when exact metadata is required (render...
VERIFY: Thermal Expansion Copy B: documented as fixed (B-INV, session 3). Friendly Chests: fixed + user PASS ("Client renders singles / server pairs"). Actually Additions: architectural po...
### TE-014 - World-save compatibility (`FMLMissingMappings`) when registry names change
MOD: Actually Additions (r26 fork → curated backport)
ORIG: 1.11.2 (reference) / 1.7.10 (fork lineage) | TARGET: 1.8.9
UNIV: Yes as a decision point.
CAUSE: Not established as a runtime defect; this is a **policy question**. The docs disagree: one set plans a mass rename with `FMLMissingMappings` remaps; another (self-marked REVOKED) cancels the rename and therefore needs no remap table.
FIX: - `API_DELTA.md` `## 8`: 1.8.9 has `FMLMissingMappingsEvent` + `MissingMapping.remap` (so old ids can be remapped to new names at world load). - The **REVOKED** decision in `ASSUMPTIONS.md`: "Existing r26 content keeps its current names … No mass rename, no sa...
FAILED: None documented as a runtime failure.
VERIFY: No runtime test recorded. The audit lists the two positions as a **contradiction** (item 5, 7) and does not resolve it. **Documentation/plan-level only.**
### TE-015 - Comparator output derived from TE contents
MOD: Extra Utilities (Drum; Survivalist Generator)
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: Yes.
CAUSE: Not a defect; a fidelity requirement. The source defines the formula explicitly.
FIX: Port the source formula, and override the 1.8.9 comparator method with the correct signature. Drum: comparator from fill = `amount*14/capacity`, floor, **+ 1**. Survivalist Generator: "comparator from [energy]" stored in the TE.
FAILED: None documented.
VERIFY: Drum: user-verified 2026-11-27 including "comparator levels". **RUNTIME (user-reported, per document)**.
### TE-016 - Capability attach to a TE / player
MOD: Refined Storage (`refined storage porting project`); Baubles
ORIG: 1.11.2 | TARGET: 1.8.9
UNIV: Partial — capability attach semantics differ by version.
CAUSE: Refined Storage: "1.8.9 Forge only REGISTERS that capability, never attaches it to players (verified in Forge sources), so it is always null." Baubles: the nested-Item subscription never fired.
FIX: - Refined Storage: wrap explicitly — `new PlayerMainInvWrapper(player.inventory)`. - Baubles: subscribe to the **parent** `AttachCapabilitiesEvent` and filter `instanceof Item` (via `itemCapabilityAttach`).
FAILED: - Assuming `player.getCapability(ITEM_HANDLER_CAPABILITY)` returns a handler on 1.8.9. - Subscribing to the nested `AttachCapabilitiesEvent.Item` (Baubles: "the nested-It...
VERIFY: Refined Storage: "Redeployed … Prism jar 0 hits twice. Awaiting user retest (grid shift-click both directions)." Later committed `74194a5` with "user-verified in Prism". Baubles: "...
### TE-017 - Ghost tile: auto-created empty TE shadowing the restored one
MOD: DartCraft (1.5.2→1.8.9)
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: Yes as a trap for `BlockContainer` TEs restored programmatically.
CAUSE: `Chunk.setBlockState:733-741` auto-creates an empty tile entity, which then shadows the one being restored.
FIX: "Purge auto-created empty tile (`removeTileEntity` after `setBlockState`, before install) + `updateContainingBlockInfo()`." Closed as C1 — "VERIFIED fixed (ghost-purge + `updateContainingBlockInfo`)", after an initial "auto-created empty tile" root-cause corre...
FAILED: None documented for the final fix.
VERIFY: KNOWN_ISSUES C1: "VERIFIED fixed … user PASS Survival-only." **RUNTIME (user-reported, per document)**.
### TE-018 - `TileEntity.validate()` must call `super.validate()`
MOD: Extra Utilities; openblocks implied
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: Yes.
CAUSE: 1.8.9 needs the `super.validate()` call to clear `tileEntityInvalid`; the source skipped it.
FIX: `TileEntity.validate()` now calls `super.validate()`. Labelled `// DEVIATION (LIFECYCLE): source skipped it; 1.8.9 needs it to clear `tileEntityInvalid`."` The same pattern recurs at `## Milestone 11` item 1 ("M1 precedent").
FAILED: - Overriding `validate()` without `super.validate()` (the source behaviour, explicitly labelled a DEVIATION in the port).
VERIFY: Documented as a labelled deviation; builds GREEN. **BUILD_VERIFIED**; no dedicated runtime test cited for this item.
### TE-019 - `TileEntity.worldObj` is `protected` on 1.8.9; use `getWorld()`
MOD: LogisticsPipes (plan; verified against 1.8.9) and generally
ORIG: 1.5.2 | TARGET: 1.8.9
UNIV: Yes as an API fact.
CAUSE: 1.8.9 makes the `worldObj` field `protected`; external access must use `getWorld()`.
FIX: Call `getWorld()`.
FAILED: - Direct field access from outside the TE/subclass.
VERIFY: The audit quotes the LP verification matrix as a verified claim ("verified in matrix §B C4"). **Documentation-level**; LP has no implementation.
### TE-020 - Missing base TE registration causes NBT save failure
MOD: IC2 Classic (`porting ic2c to 1.8.9 project`, 1.10.2 source)
ORIG: 1.10.2 | TARGET: 1.8.9
UNIV: Yes as a checklist item.
CAUSE: The concrete machine TEs were registered but the shared **base** TE class was not, so the base TE's data could not be saved/loaded. (The audit words it: "the base `TileEntityBlock` … was never registered".)
FIX: Register the base TE class (in addition to the concrete subclasses) so its NBT round-trips.
FAILED: None documented.
VERIFY: Listed under `AUDIT.md` §"Fixed by this audit" #8 and `PORTING_STATUS.md` §Done. **BUILD_VERIFIED / audit-level**; client re-tests were pending for the surrounding slice.

########## FILE: 08_mixins_asm_at.md ##########
### MIXIN-001 - No Mixin annotation processor on Gradle 2.7 / MixinBooter ships no compile-time AP
MOD: offhand (Offhand Backport) — enabled by vendored MixinBooter 11.17
ORIG: 1.9 (vanilla offhand source); MixinBooter targets 1.8–1... | TARGET: 1.8.9 (Forge 11.15.1.2318, FG 2.1, Gradle 2.7, JDK 8, M...
UNIV: the "no AP path → compile-only jar + SRG-direct" strategy is a general
CAUSE: Documented as: the MixinBooter published jar "has runtime + annotations but NO compile-time AP (`tools/obfuscation` absent)" (`offhand/PORTING_LOG.md` §M2 item 1), and "No annotation processor on Gradle 2.7" (`offhand/build.gradle` lines 17–19). The upstream M...
FIX: Compile against a machine-local copy of the published MixinBooter jar: `dependencies { compile files('libs/mixinbooter-11.17.jar') }` (`offhand/build.gradle` lines 37–39). Do **not** bundle it; FG 2.1 `jar` "packs only sourceSets output + resources" (`offhand/...
FAILED: - First attempt: hand-write `mixins.offhand.refmap.json` with entries traced 1:1 to `joined.srg` (1.8.9) + stable_22 methods/fields.csv (`offhand/PORTING_LOG.md` §M2 item...
VERIFY: - BUILD_VERIFIED: `gradlew.bat build --offline` GREEN; final M2 jar contains the mixin config and no `org/spongepowered` classes (`offhand/PORTING_LOG.md` §M2). This is build evide...
### MIXIN-002 - CleanMix 0.7.2 rejects classic-format refmaps (`Invalid REFMAP JSON`)
MOD: offhand (MixinBooter 11.17 uses CleanMix 0.7.2)
ORIG: 1.9 (source); MixinBooter targets 1.8–1.12.2 | TARGET: 1.8.9
UNIV: "if the Mixin backend rejects classic refmaps, ship SRG-direct + `remap=false`
CAUSE: CleanMix 0.7.2 "does NOT accept the classic owner-keyed refmap format" — it uses a mixin-keyed format (`mappings: {mixin/path: {member: "Lowner;srg+desc"}}`). This was "proven from its own jar (`mixins.mixinbooter.refmap.json` extracted)" (`offhand/PORTING_LOG...
FIX: Delete the refmap entirely and use SRG-direct, refmap-less mixins: `@Inject(method="func_...")` strings, `@Accessor("field_70458_d", remap=false)` instead of `@Shadow`, and `remap=false` everywhere (`offhand/PORTING_LOG.md` §M2 Failure 2 fix; `offhand/ARCHITEC...
FAILED: - Shipping a classic-format `mixins.offhand.refmap.json` (owner-keyed) — rejected by CleanMix at boot as above. This is a preserved failed approach.
VERIFY: - BUILD_VERIFIED: post-fix `build --offline` GREEN; no refmap in jar (`offhand/PORTING_LOG.md` §M2). - RUNTIME: `mixinbooter.log` after the fix showed `Preparing mixins.offhand.jso...
### MIXIN-003 - FG 2.1 reobf converts code refs to SRG but leaves annotation strings untouched
MOD: offhand
ORIG: 1.9 (source) | TARGET: 1.8.9
UNIV: this is a general FG 2.1 reobf property for annotation-string-based frameworks.
CAUSE: Not a defect — an established behavior. Documented as: "FG 2.1 reobf converts vanilla code refs to SRG — PROVEN via javap on the Friendly-Chests production jar AND on our own jar (all bodies show func_/field_; `@Shadow player` declaration keeps MCP name, so th...
FIX: Rely on: code references become SRG after reobf (verified with `javap`), while annotation strings survive reobf unchanged (verified with `javap -v`). Therefore write SRG names directly in `@Inject`/`@Accessor` annotation strings, and use the interface/forwarde...
FAILED: None documented for this specific fact. (The incorrect conclusion drawn from it — "the refmap field entry is load-bearing" — is covered in MIXIN-002.)
VERIFY: - BUILD_VERIFIED via `javap`/`javap -v` on the Friendly-Chests production jar and on the offhand jar (`offhand/PORTING_LOG.md` §M2 item 2; `offhand/PORTING_STATUS.md` §Authorities)...
### MIXIN-004 - `@Invoker`/`@Accessor` only resolve members declared in the target class (not superclass)
MOD: offhand
ORIG: 1.9 (source) | TARGET: 1.8.9
UNIV: applicable to any Mixin usage where the member lives in a superclass.
CAUSE: "invokers only resolve members declared in the target class, and the method lives in Container" (`offhand/PORTING_LOG.md` §M4 Failure). Same rule applies to `@Accessor`: "`@Invoker`/`@Accessor` only resolve members declared in the target class" (`offhand/ARCHI...
FIX: Add a second mixin on the superclass that exposes the member through an interface, then call through that interface from the target mixin: - `MixinContainer` (target `Container`) exposes `func_75146_a` via `OffhandContainerAccess`. - `MixinContainerPlayer` cal...
FAILED: - Declaring the `@Invoker` on the subclass mixin (`MixinContainerPlayer`) for a method that lives in the superclass — documented apply failure.
VERIFY: - BUILD_VERIFIED: rebuild after fix GREEN; invoker string present in jar (`offhand/PORTING_LOG.md` §M4). - RUNTIME: M4 GUI placement "VERIFIED by user ... 'exactly like 1.9'" (`off...
### MIXIN-005 - A mixin must never extend its own target (but may extend the target's superclass)
MOD: offhand
ORIG: 1.9 (source) | TARGET: 1.8.9
UNIV: stated as a general Mixin rule.
CAUSE: Root cause not established in the documentation. The rule is stated as proven by apply failure ("never the target itself (startup crash, proven)"; `offhand/ARCHITECTURE.md`), but the underlying Mixin reason is not documented.
FIX: Never extend the mixin's own target. If compile-time access to inherited members is needed, extend the target's **superclass** — e.g. `MixinGuiInventory extends GuiContainer` — used "only to access inherited members at compile time" (`offhand/ARCHITECTURE.md`)...
FAILED: - A mixin extending its own target class — caused startup crashes (documented as recurring, "Two startup crashes"). Preserved as a failed approach. - `MixinRenderPlayer` ...
VERIFY: - RUNTIME: the fix was followed by a booting client; the audit records the crashes and the eventual successful builds (`offhand/PORTING_LOG.md` §M5). The precise runtime confirmati...
### MIXIN-006 - Mixin config `package` must be a dedicated subpackage, not the whole mod package
MOD: offhand
ORIG: 1.9 (source) | TARGET: 1.8.9
UNIV: general Mixin-config hygiene (keep mixins in a dedicated package).
CAUSE: The mixin config `package` covered the whole mod package, "so Mixin blocked FML from loading any of our classes" (`offhand/PORTING_LOG.md` §M2). The mod's own classes (`OffhandMod`, etc.) were inside the declared mixin package.
FIX: Move mixins into a dedicated subpackage `com.wassi.offhand.mixin` and narrow the config `package` to it (`offhand/src/main/resources/mixins.offhand.json` line 2: `"package": "com.wassi.offhand.mixin"`). The fix is described as MECHANICAL.
FAILED: - Setting `package` to the entire mod package `com.wassi.offhand` — caused the crash. Failed approach preserved.
VERIFY: - BUILD_VERIFIED: rebuild GREEN with mixin at `com/wassi/offhand/mixin/`. - RUNTIME: subsequent boot showed the mixin APPLY line (`offhand/PORTING_LOG.md` §M2).
### MIXIN-007 - MixinBooter wiring: manifest `MixinConfigs`, hard dependency, `"client"` section, apply logs
MOD: offhand
ORIG: 1.9 (source) | TARGET: 1.8.9
UNIV: manifest-based config registration and dedicated client sections are general.
CAUSE: Not a defect. MixinBooter discovers a jar via the manifest `MixinConfigs` entry ("no loader class needed"; `offhand/build.gradle` line 56). Client-only mixins must not load on the dedicated server.
FIX: - Set the jar manifest: `'MixinConfigs': 'mixins.offhand.json'` (`offhand/build.gradle` lines 53–60). - Declare a hard dependency `required-after:mixinbooter` in `@Mod` so Forge blocks launch with a clean missing-dependency screen (`offhand/DEPENDENCIES.md`; `...
FAILED: - A `MixinConfigs` value pointing to a package that covered mod classes — see MIXIN-006. - Running without MixinBooter: `ClassCastException: InventoryPlayer cannot be cas...
VERIFY: - BUILD_VERIFIED: manifest `MixinConfigs` in the shipped jar (`offhand/PORTING_LOG.md` §M2). - RUNTIME: user-verified — mixin APPLY clean, dep-gate missing-dependency screen naming...
### MIXIN-008 - Avoid `@Inject` into constructors; cross-instance access via interface, not class-cast
MOD: offhand
ORIG: 1.9 (source) | TARGET: 1.8.9
UNIV: general Mixin pattern for adding state to vanilla classes.
CAUSE: Documented design constraint: `@Inject` into `<init>` was avoided, and class-casting to a `@Mixin` class would cause a `ClassCastException` (`offhand/PORTING_LOG.md` §M2 item 4; `offhand/ARCHITECTURE.md`).
FIX: - Inject into methods other than the constructor and use a lazy null-guard in `offhand$all()`. - Access across instances through an interface (`OffhandInventoryAccess`) implemented by the mixin, never by casting to the mixin class.
FAILED: - Casting to the `@Mixin` class to reach the added field/interface — "class-cast to a @Mixin class would CCE" (`offhand/PORTING_LOG.md` §M2 item 4). Failed approach prese...
VERIFY: - BUILD_VERIFIED: jar includes `OffhandInventoryAccess` and `MixinInventoryPlayer`. - RUNTIME: NBT round-trip through real playerdata and death-drop were user-verified (`offhand/PO...
### MIXIN-009 - Friendly Chests per-mod ASM transformer targets do not exist on 1.8.9
MOD: Friendly Chests (1.12.2)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: any original mod that ships per-mod integration transformers must have those
CAUSE: Documented: "Quark / Lootr / CarryOn transformers from 1.12.2 have no 1.8.9 targets (those mods postdate 1.8.9)" (`KNOWN_ISSUES.md` item 3). The per-mod ASM was written against post-1.8.9 mods.
FIX: Keep only the vanilla transformation surface: 3 vanilla classes + AT. Generic `BlockChest` subclasses inherit support automatically via the default `Block.isEqualTo` matcher (`ARCHITECTURE.md` §1). Atum-on-1.8.9 support was declared possible but not planned.
FAILED: None documented as attempted — the port explicitly did not port those transformers ("No Quark/Lootr/CarryOn transformers (post-1.8.9 mods)"; `ARCHITECTURE.md` §5).
VERIFY: - Not a runtime behavior; this is a scope decision recorded in docs. - BUILD_VERIFIED: the port builds with only the vanilla transformers (`PORT_STATUS.md` §Build status).
### MIXIN-010 - `EventBus.register(Class)` silently registers nothing in 1.8.9 (migration never ran)
MOD: Friendly Chests (1.12.2 coremod → 1.8.9 coremod)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: general 1.8.9 Forge event-bus behavior; applies to any port from a version where
CAUSE: "`register(Class)` inspects `java.lang.Class`'s methods, finds no `@SubscribeEvent`, and registers NOTHING — silently. The 1.12.2 static-handler pattern does not exist in 1.8.9, so the migration (Load AND Save handlers) never executed once" (`Friendly-Chests-1...
FIX: 1.8.9-idiomatic event registration: public constructor + instance `@SubscribeEvent` methods + `register(new ChestMigrationHandler())` (`PORTING_LOG.md` §"Session 9"; `baubles-friendlychests.md` §K "General Forge"). The general 1.8.9 rule: "`EventBus.register(C...
FAILED: - Session 8 rewrote the fixer's pairing logic ("tryPair tries all 4 directions") to fix observed splits — this was debugging layered on a false premise, because the fixer...
VERIFY: - RUNTIME: after the fix, "Migrated lines FINALLY appear (registration fix works)" (`PORTING_LOG.md` §"Session 10"), and the migration was later verified on a clean fixture: `Migra...
### MIXIN-011 - Friendly Chests client metadata bug fixed via access transformer (`TileEntity.field_145847_g`)
MOD: Friendly Chests (1.12.2)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: general technique — widen a private vanilla field with an AT rather than calling
CAUSE: The `isChestAt` port read `tile.getBlockMetadata()` — the hooked method — which on the client (`isRemote`) returns the render-stripped meta with the TYPE bits removed, so the client always decoded SINGLE. The original reads the raw `tile.blockMetadata` field a...
FIX: Widen the raw field with an access transformer and read it directly: add `public net.minecraft.tileentity.TileEntity field_145847_g # blockMetadata` to `friendly_chests_at.cfg`, then use `tile.blockMetadata` verbatim, mirroring the original (`PORTING_LOG.md` §...
FAILED: - Reading `tile.getBlockMetadata()` on the client — the render-stripped value drops TYPE bits. Failed approach preserved.
VERIFY: - BUILD_VERIFIED: build GREEN; manifest/classes/AT verified (`PORT_STATUS.md` §Build status). - RUNTIME: user confirmed "doubles RENDER correctly ... FML log shows 'Loaded 3 rules'...
### MIXIN-012 - 1.8.9fix coremod: transformers run before FML runtime deobfuscation (silent no-op in production)
MOD: 1.8.9fix / Legacy Fixer (held-item render coremod; a fix project, not a port)
ORIG: NOT STATED (upstream reference mezz/NoPotionShift 1.9+;... | TARGET: 1.8.9 (Forge 11.15.1.2318, stable_22, Java 8)
UNIV: general coremod hazard — never assume FML runtime deobfuscation has happened when
CAUSE: Documented: "transformers run before FML's runtime deobfuscation, so the first build silently skipped everything in production (MCP/SRG matching on Notch-mapped bytes)" (`1.8.9fix/docs/CHANGELOG.md`). The transformer matched on MCP/SRG names, but at the time t...
FIX: Rewrite namespace handling to cover all three namespaces (MCP/SRG/obfuscated) "via harvested Mojang-stable names, detected structurally to dodge LocalVariableTable false hits" with always-on outcome logging; the offline harness was extended to cover all three ...
FAILED: - Matching on MCP/SRG names only, assuming the transformed class would already be deobfuscated — silently produced no transformations in production. Failed approach prese...
VERIFY: - BUILD_VERIFIED + harness: offline BakeTest / TxTest triple-namespace harness passes (`CHECKPOINTS.md` §2026-09-18). - RUNTIME: production log then showed both "patched ItemLayerM...
### MIXIN-013 - Coremod later removed; "no ASM, no coremod" preferred when an event reaches the interception point
MOD: 1.8.9fix / Legacy Fixer
ORIG: NOT STATED (fix project) | TARGET: 1.8.9
UNIV: prefer Forge events + reflection over coremods/ASM when the interception point is
CAUSE: The visual defect could not be resolved within the baked-quad approach; the residual gaps were also present without the mod ("mod-removed baseline ... shows the same flickering gaps — pre-existing pipeline look, not our regression"; `CHECKPOINTS.md` §2026-09-1...
FIX: Remove the coremod entirely: delete `src/.../coremod/` (BakePort, Transformer, Coremod), remove the `FMLCorePlugin` manifest entry and launchwrapper/ASM deps from `build.gradle`, and clean docs; the mod reverts to event-only fixes (`CHECKPOINTS.md` §2026-09-19...
FAILED: - Continued geometry sealing v1→v9; each fix "bought a new artifact" (`CHECKPOINTS.md` §2026-09-18 v7-minimal). Preserved as a failed approach. Also the depth-clamp theor...
VERIFY: - BUILD_VERIFIED: `gradlew build --offline` success after removal; jar contents verified (exactly the four classes, no `FMLCorePlugin`) (`CHECKPOINTS.md` §2026-09-19). - RUNTIME: d...
### MIXIN-014 - JEI access-transformer re-derivation: entry count 6 vs 7, private `renderModel`, `META-INF/*_at.cfg`
MOD: JustEnoughItems (JEI) 3.14.8
ORIG: 1.10.2 (Forge 12.18.3.2254, MCP snapshot_20161111) | TARGET: 1.8.9 (Forge 11.15.1.2318, MCP stable_22)
UNIV: AT re-derivation is mandatory whenever the MCP mapping changes; verify SRG
CAUSE: Mapping change `snapshot_20161111` → `stable_22` requires SRG re-derivation (`JEI/PORTING/ASSUMPTIONS.md` item 7). In 1.8.9, `RenderItem.renderModel(IBakedModel,int)` and `(IBakedModel,ItemStack)` are **private** ("the AT is load-bearing, not cosmetic", `API_D...
FIX: Re-derive the AT against stable_22: keep the 4 field entries verbatim; repath the two `RenderItem` method entries to `client/renderer/entity/RenderItem` with SRG `func_175035_a`/`func_175036_a` (confirmed in `joined.srg` with identical descriptors; MCP name `r...
FAILED: - Assuming field SRGs needed changing: "AT field entries need NO SRG change (fields.csv: `field_146999_f`=xSize, `field_147000_g`=ySize, `field_147003_i`=guiLeft, `field_...
VERIFY: - BUILD_VERIFIED: `compileJava`/`build --offline` GREEN; reobf jar 467 KB (`PORTING_LOG.md` §Tests). - RUNTIME: server log `Found 7 rules from AccessTransformer mod jar file ... je...
### MIXIN-015 - FML coremod manifest: `FMLCorePlugin` + `FMLCorePluginContainsFMLMod` + `FMLAT`
MOD: Friendly Chests (1.12.2 coremod → 1.8.9 coremod)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: applying to any 1.8.9 Forge coremod + AT jar.
CAUSE: Not a defect — a wiring requirement. FML discovers a coremod via the `FMLCorePlugin` manifest entry; a mod that contains both a coremod and an `@Mod` must declare `FMLCorePluginContainsFMLMod`; ATs are loaded via the `FMLAT` manifest entry from `META-INF`.
FIX: In `build.gradle`: - `minecraft { accessTransformer 'src/main/resources/friendly_chests_at.cfg' }` so the AT applies at deobf time (compile access) (`build.gradle` line 28). - `processResources { rename '(.+_at.cfg)', 'META-INF/$1' }` so FML loads it from `MET...
FAILED: None documented.
VERIFY: - BUILD_VERIFIED: `build --offline` SUCCESSFUL; "Manifest verified (FMLCorePlugin/ ContainsFMLMod/FMLAT), classes + META-INF AT verified" (`PORT_STATUS.md` §Build status). - RUNTIM...
### MIXIN-016 - FML `SideTransformer` rules (cross-reference)
MOD: this knowledge is about FML's own side-stripping transformer; in-scope sources
ORIG: 1.7.10 / 1.10.2 (sources) | TARGET: 1.8.9
UNIV: any mod with server/client split code must not rely on annotations that the
CAUSE: Documented (verified in source per the citing doc): a class annotated `@SideOnly(CLIENT)` that is loaded on the SERVER throws `RuntimeException`; a field/method annotated `@SideOnly(CLIENT)` is removed on the server. Removing a static field does not clean `<cl...
FIX: Cross-reference: this is FML's own transformer, owned by the FML coremod registration rather than by a user mod. The recommended mitigation in the cited port was to move client-only code into client proxy classes rather than annotate it. The subsystem extracti...
FAILED: - Relocating client-only code only partially / relying on annotations alone — mekanism instead "relocated client-only code to client proxy classes rather than annotated" ...
VERIFY: - Documented as "verified in source" by the citing doc (`mekanism/PORTING/API_DELTA.md`). - Corroborated by a mekanism server crash report cited in `mekanism.md` §K. - No independe...

########## FILE: 09_items_inventory_equipment.md ##########
### ITEM-001 - Offhand backport: additive storage, not a unified index (size stays 40)
MOD: Offhand Backport (vanilla 1.9→1.8.9)
ORIG: 1.9 (vanilla) | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: pattern for backporting a 1.9+ inventory feature to 1.8.9 without reindexing.
CAUSE: 1.8.9's `InventoryPlayer` has no offhand field (`ItemStack[1]` `field_184439_c` is 1.9) and no unified index space. Increasing `getSizeInventory()` to 41 would require reworking the armor math (see ITEM-002).
FIX: Store the offhand additively: `@Unique ItemStack[] offHandInventory = new ItemStack[1]` on `InventoryPlayer` plus an `OffhandInventoryAccess` API; keep `getSizeInventory()` at 40. The container uses a separate 1-slot `OffhandSlotInventory implements IInventory...
FAILED: None documented as attempted; the project explicitly chose additive storage from the start ("[x] M0 SCOPE LOCK (slot-first…)").
VERIFY: VERIFIED — `offhand/FEATURES.md` §Done lists M2 "user-verified in production"; the project records an M2 matrix (round-trip x2, death drop, dep-gate) proven and committed.
### ITEM-002 - 1.8.9 armor-slot math `getSizeInventory()-1-k` blocks a unified index
MOD: Offhand Backport (vanilla 1.9→1.8.9)
ORIG: 1.9 | TARGET: 1.8.9
UNIV: yes — any 1.8.9 mod extending `InventoryPlayer`/`ContainerPlayer`.
CAUSE: `ContainerPlayer` derives its armor slots from `getSizeInventory()-1-k`, so appending an offhand slot at the end shifts the armor indices. This is the documented reason the port kept storage additive instead of unified.
FIX: Keep `getSizeInventory()` at 40 and add the offhand outside the index space (ITEM-001), avoiding a rework of the `getSizeInventory()-1-k` armor math. The unified index space is explicitly deferred (`FEATURES.md` §Deferred).
FAILED: None documented as attempted.
VERIFY: VERIFIED — stated as the architecture rationale in two docs; consistent with the working M2/M3/M4 user verification.
### ITEM-003 - Offhand NBT persistence: slot id unsigned 150 / signed byte −106
MOD: Offhand Backport (vanilla 1.9→1.8.9)
ORIG: 1.9 | TARGET: 1.8.9
UNIV: relevant to backporting 1.9+ player-inventory features.
CAUSE: 1.9 serialises the offhand to NBT slot id 150. The value is written with `(byte)(k+150)`, so the unsigned 150 is stored as the signed byte −106. A port must use the same id to be faithful.
FIX: Write/read the offhand at NBT slot `-106` (unsigned 150) by injecting into `func_70442_a` (`writeToNBT`) and `func_70443_b` (`readFromNBT`). The project also injects death drop/clone/clear (ITEM-004). Mixins are SRG-direct, `remap=false`.
FAILED: None documented as attempted.
VERIFY: VERIFIED (persistence) — `offhand/PORTING_LOG.md` §M2 records round-trip proven through a real playerdata `.dat` and a fresh world starting empty; `FEATURES.md` marks M2 user-verif...
### ITEM-004 - Offhand death-drop / clone / clear injection
MOD: Offhand Backport (vanilla 1.9→1.8.9)
ORIG: 1.9 | TARGET: 1.8.9
UNIV: pattern for any additive inventory field.
CAUSE: Vanilla 1.8.9 `InventoryPlayer` methods only handle the main+armor arrays; an additive field is invisible to them.
FIX: Inject into `dropAllItems` (`func_70436_m`), `copyInventory` (`func_70455_b`), and `clear` (`func_174888_l`) to include the offhand. One-off "invisible death drops until relog" appeared once and was closed as a transient with "no mechanism found".
FAILED: None documented as attempted.
VERIFY: PARTIALLY_VERIFIED — death-drop is user-VERIFIED; `copyInventory` (clone) was "accepted on code-equivalence to 1.9 primary source … Direct runtime line pending" (documented as an a...
### ITEM-005 - Offhand GUI slot: container index 45 and the missing shield sprite
MOD: Offhand Backport (vanilla 1.9→1.8.9)
ORIG: 1.9 | TARGET: 1.8.9
UNIV: slot-wrapper + interface-forwarder patterns for 1.8.9 GUIs.
CAUSE: 1.9 `ContainerPlayer` appends `new Slot(playerInventory, 40, 77, 62)` at container index 45 with `getSlotTexture()="minecraft:items/empty_armor_slot_shield"`. The 1.8.9 client jar LACKS the `empty_armor_slot_shield` sprite, and `@Invoker` cannot reach supercla...
FIX: Use a 1-slot `OffhandSlotInventory implements IInventory` wrapper with `Slot(wrapper, 0, 77, 62)` at container index 45; borrow the 1.9 crafting layout. Provide the missing sprite by overriding `assets/minecraft/textures/gui/container/inventory.png` (1.8.9 bas...
FAILED: - `@Invoker`/`@Accessor` on a superclass member (only members declared in the target class resolve; fixed via a `MixinContainer` + `OffhandContainerAccess` interface forw...
VERIFY: VERIFIED — "M4 GUI placement VERIFIED by user … 'exactly like 1.9'." The texture delta is pixel-measured by the project.
### ITEM-006 - Offhand held-item / third-person rendering (mirrored vanilla chain, heldItemLeft=1)
MOD: Offhand Backport (vanilla 1.9→1.8.9)
ORIG: 1.9 | TARGET: 1.8.9
UNIV: relevant to backporting a second held-item slot to 1.8.9.
CAUSE: - Wrong SRG field: the `itemToRender` accessor used `field_78450_g` (equippedItemSlot, int); correct is `field_78453_b`. - The vanilla 1.8.9 hand chain is right-hand-only; the offhand needed a mirrored chain. - Exact remaining first-person placement root cause...
FIX: Third person: mirror the vanilla 1.8.9 right-hand render chain and pre-set `heldItemLeft=1` ("third-person FIXED (user-confirmed) via the mirrored vanilla 1.8.9 chain + pre-angles heldItemLeft=1"). HUD slot via `Post(HOTBAR)`. The known `heldItemLeft` model fi...
FAILED: - Multiple probe builds for first person (`E2F92373`, `E4A10F52`, `7145A44F`, `B22B037C`, `54E1FED6`, `2F3A5BCE`, `B9A77DB7`, `C0B6BE28`, `BFF072BE`, `5ADBB87D`, `2052139...
VERIFY: PARTIALLY_VERIFIED — third-person is user-confirmed FIXED; first-person "both hands render" but residual tuning ("too high/flat vs 1.9") was still in progress at audit time (M5 in ...
### ITEM-007 - Offhand coverage gaps: pickup-merge (`storeItemStack`) and pickup animation deferred
MOD: Offhand Backport (vanilla 1.9→1.8.9)
ORIG: 1.9 | TARGET: 1.8.9
UNIV: consequence of additive inventory fields (ITEM-001).
CAUSE: Additive storage (ITEM-001) means only the explicitly injected methods know about the offhand. `storeItemStack` is the method that merges a picked-up stack into existing inventory; not covering it means pickups do not merge into the offhand.
FIX: Documented as deferred future work (M-later): extend `hasItemStack`/`clearMatchingItems`/ `storeItemStack` and `decrementAnimations` to the offhand. Labelled "cosmetic"/"commands/stats/ pickup-merge only".
FAILED: None documented.
VERIFY: UNVERIFIED — explicitly deferred ("M-later"); no test of the pickup-merge path.
### ITEM-008 - Baubles: 8th slot added; offhand/shield slot position reused
MOD: Baubles (1.12.2 / Baubles 1.5.2→1.8.9)
ORIG: 1.12.2 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: no — this is a deliberate, mod-specific deviation.
CAUSE: 1.8.9 has no offhand/shield slot (the offhand backport is separate); the position (96,62) used by the shield slot was available.
FIX: Ship 8 slots as a user-directed temporary deviation: `BAUBLE_SLOTS=8`, `RING(1,2,7)`, `TRINKET(0..7)`, and `SlotBauble(7)` at (96,62). The API is unchanged for addons ("only additive slot 7 on RING/TRINKET, user-directed").
FAILED: None documented.
VERIFY: VERIFIED — `FEATURES.md` row 1/end note records the user-directed deviation; `PORTING_STATUS.md` lists it under known issues. (`FEATURES.md` intro's "All user-verified" overstates ...
### ITEM-009 - Baubles capability attach: nested `AttachCapabilitiesEvent.Item` never fires
MOD: Baubles (1.12.2 / Baubles 1.5.2→1.8.9)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: important for any 1.8.9 Forge capability attach to items.
CAUSE: On 1.8.9, subscribing to the nested `AttachCapabilitiesEvent.Item` does not fire. The exact Item-vs-Entity asymmetry mechanism is documented as **unresolved** (one doc calls it "provably never fires", another says "the exact … asymmetry is unresolved"). `Attac...
FIX: Subscribe to the parent `AttachCapabilitiesEvent` and filter with `instanceof Item` (the "proven channel"); re-subscribed in `itemCapabilityAttach`. Baubles are stored in a Forge player capability (`BaublesContainer`, an `ItemStackHandler` with change flags), ...
FAILED: - Subscribing directly to the nested `AttachCapabilitiesEvent.Item`.
VERIFY: PARTIALLY_VERIFIED — the fix is recorded and M2 user-approved, but the underlying mechanism is documented as unresolved and clone/sync rows are "code-verified" only. No runtime pro...
### ITEM-010 - Capability has no `cast()` on 1.8.9; use an unchecked `(T)` cast
MOD: Baubles (1.12.2→1.8.9)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 capability code.
CAUSE: The 1.8.9 `Capability`/`ICapabilityProvider` API has no `cast()` helper; that is a later addition.
FIX: Use an unchecked `(T)` cast (the project's documented pre-verified adaptation).
FAILED: - Using `capability.cast(...)` (1.12.2 idiom).
VERIFY: VERIFIED — recorded as "Pre-verified for M2"; consistent with the working M2.
### ITEM-011 - 1.8.9 `RenderItem` overwrites baked vertex colours (tint/shade lost)
MOD: Thermal Expansion (1.5.2→1.8.9); Extra Utilities (1.12.2→1.8.9); Refined Storage (1.11.2→1.8.9)
ORIG: 1.5.2, 1.11.2, 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 custom item models with baked colours.
CAUSE: 1.8.9's `RenderItem.renderQuads` overwrites baked vertex colours via `LightUtil.renderQuadColor` (`WorldRenderer.putColor4`). Supply shade instead via `getColorFromItemStack` tint indices, or mark the quad as coloured so the renderer preserves it.
FIX: - Use `builder.setQuadColored()` / an `IColoredBakedQuad` (the `ModelDynBucket` pattern) so `RenderItem` preserves the colours (EU M15 fix round 12). - Or supply the shade through `Item.getColorFromItemStack` tint indices (Thermal/RS). - Bake alpha directly in...
FAILED: - Relying on baked per-vertex colours alone (double-darkened / lost, EU M3i). - Baking alpha per layer (baked JSON has no per-layer alpha — bake alpha into PNGs instead, ...
VERIFY: VERIFIED — EU records the fix ("`setQuadColored()` tint preservation", fix round 12); Thermal/RS record the tint-index workaround. The audit notes repeated "baked vertex colours ov...
### ITEM-012 - `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally
MOD: IC2 Classic (1.7.10→1.8.9)
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: relevant to any 1.8.9 `ItemArmor` subclass with colour.
CAUSE: `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally; only a **negative** return means "no tint". Code that assumed `getColor()` was only consulted for dyed armour produced wrong tint.
FIX: Return a negative value from `getColor()` (or equivalent) to signal "no tint"; otherwise the armour colour is applied. The fix is in the IC2 quantum-armour path (2026-11-30).
FAILED: None documented beyond the assumption.
VERIFY: PARTIALLY_VERIFIED — recorded as fixed but "user retest pending" in the IC2 known-issues.
### ITEM-013 - Item NBT handling: private `stackTagCompound`, null-empty slots, offhand pickup-merge gap
MOD: Thermal Expansion (1.5.2→1.8.9); Baubles (1.12.2→1.8.9); Offhand Backport (1.9→1.8.9); OpenBlocks (1.12.2→1.8.9)
ORIG: 1.5.2, 1.9, 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 item/inventory code.
CAUSE: 1.8.9 `ItemStack` has no `EMPTY` and no `isEmpty()`; an empty slot holds `null`, and the NBT field is private (use accessors). The offhand's `storeItemStack` pickup-merge coverage is deferred (ITEM-007), so items picked up are not merged into the offhand. `Ite...
FIX: Use accessors for the tag; treat `null` as empty; null-guard every 1.8.9 slot read ("null for empty"). Use the `"Items"`/`"Size"` keys for `ItemStackHandler` NBT. When an item with NBT must survive a block break, stash the live TE NBT and prefer it in `getDrop...
FAILED: - Checking `stack.isEmpty()` / comparing to `ItemStack.EMPTY` (1.9+ idiom). - Accessing `stackTagCompound` directly. - Expecting pickups to merge into the offhand (covera...
VERIFY: VERIFIED for the API facts (private field; null-empty). UNVERIFIED for the offhand pickup-merge (the gap is explicitly deferred). The tank NBT-stash drop is described as fixed but ...
### ITEM-014 - Held-item roll 170 for asymmetric full blocks (third-person `scale(-1,-1,1)`)
MOD: Extra Utilities (1.12.2→1.8.9)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: applies to 1.8.9 third-person held custom blocks.
CAUSE: Third-person held items render inside `RendererLivingEntity` with `scale(-1,-1,1)`; an asymmetric full block needs a roll of 170 to appear upright (a roll of 0 leaves it inverted/mirrored). The earlier fix used roll 0, which was wrong.
FIX: Set the third-person roll to 170 for asymmetric full blocks. For a vertically symmetric model (e.g. the drum), the 170 roll was correctly dropped and 0 is used ("the verified reference port uses 0"). The `display` transform is still required (MODEL-018).
FAILED: - `display.thirdperson.rotation` roll 0 (spikes upside-down, M3h).
VERIFY: VERIFIED — EU records the roll fix (M3h 0→170) and the later symmetric-model correction (fix round 13 drops the 170 roll for the drum).
### ITEM-015 - `LayerHeldItem` applies an extra 0.375 scale to `renderType == 2` items (chest path)
MOD: Applied Energistics 1 (1.5.2→1.8.9); IC2 Classic (1.7.10→1.8.9); Thermal Expansion (1.5.2→1.8.9)
ORIG: 1.5.2, 1.7.10 | TARGET: 1.8.9
UNIV: yes for 1.8.9 custom blocks rendered as items.
CAUSE: 1.8.9 `LayerHeldItem` applies an extra 0.375 scale to `renderType == 2` ItemBlocks (do not double-apply). Render type `2` is the legacy chest path; `LayerHeldItem` composes a chest transform. The correct render type for a machine block is `3` (MODEL-007).
FIX: Use render type `3` (+ `canRenderInLayer()==false`) or `-1` (which drops digging particles); if the 0.375 scale is applied by `LayerHeldItem`, do not apply it again. The `display` block (MODEL-018) handles the held perspective.
FAILED: - Machine/engine blocks using render type `2` → "mirrored/flipped oversized held item" (Thermal `S3-F4-1`). - Double-applying the 0.375 hand scale in custom render code.
VERIFY: VERIFIED — AE1 warnings + IC2 landmines + Thermal's recorded `S3-F4-1` fix.
### ITEM-016 - Inventory item brightness: dark inventory spikes; no per-quad diffuse opt-out
MOD: Extra Utilities (1.12.2→1.8.9)
ORIG: 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 item model brightness.
CAUSE: 1.8.9 has NO per-quad diffuse opt-out in `BakedQuad` (the 1.10.2 flag XU2 relies on is absent), and `RenderItem` applies stock lighting to hand/GUI quads. Combined with `RenderItem` overwriting vertex colours (ITEM-011), baked shade double-darkens the item.
FIX: Use "unshaded white item quads" — i.e. bake the quad white/no-shade and control brightness through the tint index (`getColorFromItemStack`) or a coloured quad (ITEM-011). EU also records "1.8.9 blends item quads with stock src-alpha in hand and GUI; bake alpha...
FAILED: - Withholding diffuse via the 1.10.2 per-quad flag (does not exist on 1.8.9). - Relying on baked per-vertex brightness (overwritten).
VERIFY: PARTIALLY_VERIFIED — recorded as fixed in the port log; brightness/tint correction took multiple passes and an unverified runtime link is explicitly noted.
### ITEM-017 - Item model resolution from variant names / per-meta cache and damageable-item metadata collapse
MOD: Extra Utilities (1.12.2→1.8.9); Thermal Expansion (1.5.2→1.8.9); OpenBlocks (1.12.2→1.8.9); Refined Storage (1.11.2→1.8.9)
ORIG: 1.5.2, 1.11.2, 1.12.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 item-model resolution.
CAUSE: - `ItemModelMesher`'s per-meta cache is checked BEFORE the mesh, so registering only meta 0 pins that sprite for all metas (EU M12 fix round 4). - A damageable item collapses metadata via `ItemModelMesher.getMetadata` → returns 0 (Thermal). - Item model *files...
FIX: Register item models for every metadata/variant (EU: metas 0–11); use `ModelBakery.registerItemVariants`/`addVariantName` for mesh MRLs; register at end of preInit (MODEL-020). For a damageable item, keep the durability bar via `showDurabilityBar` if desired (...
FAILED: - Registering a single item model for meta 0 when metadata varies (EU M3j; "pick-block missingno → register item models metas 0–11"). - Assuming the `#inventory` string b...
VERIFY: VERIFIED — EU records the per-meta registration fix (metas 0–11) and the per-meta cache pinning (M12 fix round 4); Thermal records the damageable-item collapse.
### ITEM-018 - No `ItemColors`/`BlockColors` registries on 1.8.9; use `getColorFromItemStack`/`colorMultiplier`
MOD: JEI (1.10.2→1.8.9); IC2 Classic; Refined Storage (1.11.2→1.8.9); Thermal Expansion
ORIG: 1.5.2, 1.10.2, 1.11.2 | TARGET: 1.8.9
UNIV: yes for 1.8.9 tinting.
CAUSE: The 1.8.9 API has no `Minecraft.getBlockColors`/`getItemColors` registries. Block tint is `Block.colorMultiplier(World, BlockPos, int)`; item tint is `Item.getColorFromItemStack(ItemStack, int)`.
FIX: Override `Item.getColorFromItemStack(stack, tintIndex)` (return negative for no tint — ITEM-012) and `Block.colorMultiplier`. Refined Storage records `ItemColors → getColorFromItemStack` as a "NO EQUIVALENT resolution".
FAILED: - Registering tint handlers via `ItemColors`/`BlockColors` (1.9+). - Expecting world-independent colour to still receive world context — JEI deviates: "Colors via `getCol...
VERIFY: VERIFIED — the API absence and substitutions are recorded across four ports; JEI lists the world-independence as a declared behavioural deviation.

########## FILE: 10_gui_containers.md ##########
### GUI-001 - `GuiContainer.drawScreen` dims the background itself (do not call `drawDefaultBackground()` as well)
MOD: Baubles 1.5.2
ORIG: 1.12.2 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — any 1.8.9 `GuiContainer` subclass ported from a version whose
CAUSE: The ported `drawScreen` called `drawDefaultBackground()` **and** `super.drawScreen()`. The same two calls exist in the 1.12.2 source, but in 1.8.9 `GuiContainer.drawScreen` already dims the background itself (the first statement of the vanilla method), so the ...
FIX: Drop the explicit `drawDefaultBackground()` call; let `super.drawScreen()` dim exactly once (vanilla parity, "identical pixels to a vanilla container screen").
FAILED: Carrying both `drawDefaultBackground()` and `super.drawScreen()` over from the 1.12.2 source verbatim. (The audit frames this as the recurrence class "GUI double-dim".)
VERIFY: BUILD_VERIFIED (rebuilt GREEN, zero warnings) with **screenshot evidence**; jar SHA256 recorded and Prism copy hash-matched. The log states "NOT committed (commit M3b after this re...
### GUI-002 - GUI textures & slot art: transparent-RGB flood-fill and replacing slot frames
MOD: Baubles 1.5.2 (slot-7 divider); offhand (1.9); Tinkers' Construct (armor ghost icons)
ORIG: 1.12.2 (Baubles); 1.9 (offhand); 1.7.10 (Tinkers') | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: The flood-fill and `getSlotTexture` mechanisms are general 1.8.9 practices.
CAUSE: Three distinct documented causes: 1. **Stray RGB under transparent pixels.** `expanded_inventory.png` had residual colour under transparent texels, which the 1.8.9 render path exposed; source `ring.png` did not (its transparent regions were already black-on-bl...
FIX: - Flood-fill transparent RGB per pixel (opaque pixels and alpha untouched) for GUI art that has residual colour; keep the source bytes where the fill is a no-op (verified per-pixel). - Repaint a donor divider that lands on a panel-adjacent edge to the exact so...
FAILED: - Copying a texture without an alpha/transparent-RGB pass, then seeing halos. - A blanket note "no 1.8 equivalent" for a slot-background method that has a 1.8.9 replaceme...
VERIFY: - Baubles: pixel dumps / ImageIO scripts, "opaque count identical (29598)", zoom-verified, jar SHA256 + Prism hash match; NOT committed at the time of the fix. - Tinkers': "`getSlo...
### GUI-003 - GUI button update from the netty thread → client NPE (Mekanism `GuiTeleporter.updateButtons`)
MOD: Mekanism (abandoned 1.8.9 branch; source 1.7.10)
ORIG: 1.7.10 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — any GUI mutation driven from a packet handler.
CAUSE: `PacketPortableTeleporter` handles `DATA_RESPONSE` on the **netty thread**. If the reply is processed while the client is inside `displayGuiScreen()` (`currentScreen` set but `initGui()` has not created the buttons yet), the button field is null at `updateButt...
FIX: Schedule the GUI update onto the client thread via `Minecraft.getMinecraft().addScheduledTask(...)` (reobfuscated `Minecraft.func_152344_a`) in `ClientProxy.handleTeleporterUpdate`. This removes the race and follows the 1.8.9 rule that no world/GUI work happen...
FAILED: The source mutated the live `GuiTeleporter` directly from the network handler and read `Minecraft.currentScreen` there — off the main thread and before `initGui()` comple...
VERIFY: `PORTING_STATUS.md` P0-7 is "fixed (user-verified)"; `javap` shows the scheduled task in the reobf jar; user re-tested in-game. No stored evidence file in the audited doc set.
### GUI-004 - GUI side-tabs must be the real framework, not a hand-rolled approximation
MOD: DartCraft Beta 0.1.20
ORIG: 1.5.2 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: The "copy the real framework rather than approximate it" lesson is general.
CAUSE: The tab chrome is non-trivial (right-edge stacked tabs, open/close animation, sibling-close, per-side last-tab reopen, tab skins + icons). A hand-rolled approximation did not match; and CoFH/TE are not dependencies, so the framework had to be copied, not depen...
FIX: Copy the TE 1.8.9 CoFH tab framework into `bluedart.*` (no CoFH class bundled, so no clash): `gui/GuiRoot`, `gui/SessionVars`, `gui/element/ElementRoot`, `gui/element/TabRoot` (TE source verbatim; only skin paths changed), `render/IconRegistry`, `render/Render...
FAILED: - Folding tab content into always-on overlays (overlapped tanks/inventory). - A self-contained `GuiTab` approximation (user-rejected: "i want a rewrite, just take the tab...
VERIFY: BUILD_VERIFIED ("Clean build GREEN (`F935907D…`), jar verified, deployed hash-matched, smoke PASS (preInit clean, EULA stop)"). The user verdict on `F935907D` is PENDING (`HANDOFF....
### GUI-005 - Progress-bar `short` truncation (GUI-side view of the container channel)
MOD: Thermal Expansion 2.4.6.0 + CoFH Core 1.5.2.5
ORIG: 1.5.2 (classic); 1.7.10 (archive) | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: The 16-bit truncation is a vanilla wire fact.
CAUSE: - Server→client GUI values ride `ICrafting.sendProgressBarUpdate`/`updateProgressBar`; the wire (S31/S30) carries **shorts**, so values ≥ 65536 are corrupted. - Classic: the GUI fluid progress bar drew `myTile.getTankLiquid()`, but the tank filled only at `pro...
FIX: - Split each 32-bit value into lo/hi 16-bit halves on separate bar indices, **capacity first**, and reassemble on the client (see the networking file's NET-005 for the index map). - Classic Crucible/Transposer: `getTankLiquid()` falls back to `renderLiquid` (t...
FAILED: - Sending a full capacity/energy value on one bar (the 1.5.2 source behaviour). - Nulling the client fluid at amount 0 (classic).
VERIFY: - Archive: "Harness-verified at 120000 RF" (`ARCHITECTURE.md` `### 13.3`). - Classic: `S6-F3-2` fixed; regression server smoke PASS (`asserts_matched=7`, `exceptions=0`); slice 6 G...
### GUI-006 - Shift-pull: players have no `ITEM_HANDLER_CAPABILITY` on 1.8.9 (wrap the player inventory)
MOD: Refined Storage (1.11.2 → 1.8.9, "TREE B")
ORIG: 1.11.2 | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — use `PlayerMainInvWrapper(player.inventory)` on 1.8.9 instead of player
CAUSE: The code fetched the player inventory through `player.getCapability(ITEM_HANDLER_CAPABILITY)`. On 1.8.9 Forge only **registers** the `ITEM_HANDLER_CAPABILITY`; it never attaches it to players, so the lookup is always null. `ItemHandlerHelper.insertItem` then n...
FIX: Wrap the player inventory explicitly: `new PlayerMainInvWrapper(player.inventory)` in `ItemGridHandler` and `ItemGridHandlerPortable`.
FAILED: Using `player.getCapability(ITEM_HANDLER_CAPABILITY)` (the 1.11.2 pattern). The push path already worked because it never used capabilities.
VERIFY: Hash-verified redeploy (`SHA256 361E7325…B710`, "Prism jar 0 hits twice"); "Awaiting user retest (grid shift-click both directions)". BUILD_VERIFIED + deploy-verified; user result ...
### GUI-007 - Slot coordinate mapping: port the *canvas/layout*, not just the slot coordinates
MOD: offhand (offhand backport from vanilla 1.9)
ORIG: 1.9 (vanilla) | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — "same numbers ≠ same pixels" for slot layouts (the same lesson recurs for
CAUSE: "Same coords, different canvas." 1.9 moved its crafting cluster (result `144,36 → 154,28`; grid `88,26 → 98,18`; label `86,16 → 97,8`) to free the offhand pocket at `(77,62)`; on the 1.8.9 canvas the slot shared an edge with the grid. `GuiInventory` has no off...
FIX: Port the 1.9 layout: - Container slots 0–4 moved to 1.9 coords via a slot-list accessor (`Container.inventorySlots = field_75151_b` exposed through `OffhandContainerAccess`); slot `x`/`y` are public fields. Indices/order/behaviour untouched. - "Crafting" label...
FAILED: Placing the slot at the 1.9 coordinates without moving/porting the rest of the crafting layout and without updating the GUI texture frame.
VERIFY: "M4 GUI placement VERIFIED by user (2026-09-27): 'exactly like 1.9'." BUILD_VERIFIED (build GREEN) + user-verified. Jar SHA256 `5CB7E485…BB1438`, Prism copy hash-matched, no Gradle...
### GUI-008 - Container slot indices & shift-click transfer routing (generic `transferStackInSlot` else / direct-field `SlotItemHandler`)
MOD: offhand (1.9→1.8.9); Refined Storage (1.11.2→1.8.9)
ORIG: 1.9 (offhand); 1.11.2 (RS) | TARGET: 1.8.9 / Forge 11.15.1.2318
UNIV: Yes — the `SlotItemHandler` direct-field rule and the generic-transfer check are
CAUSE: - offhand: no change needed at the source level, but the port must confirm the container index arithmetic. 1.8.9 `ContainerPlayer` derives armor slots from `getSizeInventory()-1-k`; the generic `else` block merges `9..45`, so an offhand slot at index 45 is nev...
FIX: - offhand: keep the vanilla generic transfer; do not add offhand shift-click targeting. - RS: pass the live inventory to the super and override **all six** slot ops (`getStack`, `putStack`, `isItemValid`, `decrStackSize`, `getItemStackLimit`); elsewhere null-g...
FAILED: - Porting the 1.11 `getItemHandler()` virtual-override pattern to 1.8.9. - Assuming shift-click will target a newly appended slot index without checking the generic else ...
VERIFY: - offhand: transferStackInSlot behaviour asserted from the verified identical `ContainerPlayer:174`; M4 user-verified for placement. - RS: `DISK MANIPULATOR FREEZE FIX` and `EXTERN...
### GUI-009 - BFS / graph discovery: preserve the algorithm and guard unloaded/neighbouring chunks
MOD: BuildCraft (pump), Applied Energistics 1 (ME grid), IC2 (energy net)
ORIG: 1.5.2 (BC); 1.6.4 / 1.5.2 (AE1); 1.7.10 (IC2 classic) | TARGET: 1.8.9 (BC, AE1 1.8.9); 1.7.10 (AE1 port, IC2 classic)
UNIV: Guarding unloaded chunks before neighbour/BFS probes is general.
CAUSE: - AE1 1.7.10 `TileCableBase.validate()` probed neighbour chunks and caused a `StackOverflowError` in the server tick loop when a neighbour chunk was unloaded. - The BFS/visit order itself is behavioural (BuildCraft pump: "visit +X, -X, +Z, -Z, then +Y"; IC2 en...
FIX: - Guard chunk-existence before probing: `ChunkProvider.chunkExists` + lazy rebuild (AE1 1.7.10 "Client fix 3-3"). - Preserve the exact BFS order and comparison semantics: BuildCraft pump compares raw `Block` identity and BFS order `+X, -X, +Z, -Z`, then `+Y`; ...
FAILED: Probing neighbour chunks during `validate()` without an existence guard (AE1 1.7.10).
VERIFY: - BuildCraft pump: "VERIFIED … source-only BFS with Block identity" (`FEATURE_LEDGER.md` line 240); server- and client-verified per the ledger. - AE1 1.7.10: chunk-load stack-overf...

########## FILE: 11_worldgen_determinism_traps.md ##########
### WORLDGEN-001 - Java `HashMap` iteration order is a live parity dependency
MOD: Vanilla Minecraft (studied by the `brainstorming` project)
ORIG: 1.8.9 | TARGET: 1.8.9 (from-scratch Rust rewrite)
UNIV: Any Java→other-language port of 1.8.9 worldgen that must match loot/structure output bit-for-bit.
CAUSE: Java `HashMap` iteration order depends on spread hash, doubling resize, `treeifyBin` early resize (9th colliding key), and `Integer`/`Long` hash codes. — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` `## Open threads`. Consumers: - `Enchan...
FIX: - Model Java `HashMap` order (`mc-core::jhash`), including the 9th-colliding-key `treeifyBin` early resize; actual treeification (8+ entries in a bin at capacity ≥ 64) is deliberately **not** modelled and the docs rely on no bin reaching 8 in the modelled maps...
FAILED: - Relying on map insertion order in the port. - Expecting structure placement to be a pure function of `(seed, chunk)` when two starts meet one box.
VERIFY: `mc-core::jhash` verified for "16 insertion orders / 301 keys, including the `treeifyBin` early resize at the 9th colliding key"; `jhash_parity` harness green (per docs). — `brains...
### WORLDGEN-002 - Exact RNG draw order and eager evaluation/short-circuit
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: All deterministic worldgen.
CAUSE: Vanilla advances one shared RNG per pass; any reorder, extra draw, or removed short-circuit shifts all subsequent draws. `java.util.Random` is an LCG with rejection sampling. — `staging\_audit\brainstorming.md` §K.1.
FIX: - Reproduce draw counts and short-circuits exactly; keep the per-pass shared `Random`. - `TerrainGen::populate_chunk` runs the four covering passes in `ChunkProviderGenerate.populate`'s order on **one** shared world and **one** per-pass `Random`: structures (m...
FAILED: - `WorldGenIceSpike` edge `nextFloat()` must be **short-circuited** (drawing it unconditionally diverges). — §M. - `WorldGenCanopyTree` second leaf layer off-by-one at `t...
VERIFY: Harness-caught (the noise harness "caught a real accumulate-vs-clear bug"; canopy/spike fixed and parity-green). — `staging\_audit\brainstorming.md` §G.
### WORLDGEN-003 - Biome-cache index transposition: caves `x + z*16` vs surface `z + x*16`
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: 1.8.9 terrain/cave generation.
CAUSE: "Caves/ravines read biomes at `x + z*16` while the surface pass reads the same array transposed (`z + x*16`)." — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` `## Done so far`.
FIX: - Transcribe both indexing forms verbatim (surface `z + x*16`; caves/ravines `x + z*16`). — same headings.
FAILED: - Assuming one canonical index; using a single indexing helper for both passes.
VERIFY: Fixed and recorded (session 7 area / "Done so far"); parity-green per docs.
### WORLDGEN-004 - Cave vs ravine liquid and metadata differences
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: 1.8.9 cave/ravine generation.
CAUSE: "Caves fill below y=11 with `Blocks.lava` (id 11), ravines with `Blocks.flowing_lava` (id 10); caves strip meta off the replaced floor, ravines keep it." — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` `## Done so far`.
FIX: - Reproduce per-pass: cave → lava id 11 + strip floor meta; ravine → flowing_lava id 10 + keep floor meta. — same headings. - "cover** `caves_parity` misses [the case] 'ravines writing a top block and caves stripping the meta off a mesa floor'" — transcribed a...
FAILED: - Treating cave and ravine carve passes as sharing the same fill/meta rule.
VERIFY: Documented ("## Done so far"). Two branches have unit tests but no corpus coverage.
### WORLDGEN-005 - Height map = `1 +` highest block with `getLightOpacity() != 0`; pre-decoration
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: Any 1.8.9 chunk-height/skylight reproduction.
CAUSE: "The height map is built by `Chunk.generateSkylightMap`, i.e. it is `1 +` the highest block with `getLightOpacity() != 0` (water/ice are opaque-ish, lava/snow layers are not)." — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` Height map not...
FIX: - Use the light-opacity rule and the dumped `chunk::light_opacity` table + material-air set (dumped from the live game by `BlockTableOracle`; re-run if the block set changes). — `brainstorming\handoff.md` Height map notes. - Note scope: `heightMapMinimum` and ...
FAILED: - Using a hand-rolled "solid block" predicate instead of `getLightOpacity() != 0`.
VERIFY: Table dumped from live game; `worldgen_parity` (canonical chunk: blocks + biome array + height map) green per docs.
### WORLDGEN-006 - Structure grid-placement seeds and biome gates
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: 1.8.9 structure placement parity.
CAUSE: Grid placement is a pure function of the world seed with fixed per-structure constants: - `MapGenScatteredFeature` grid seed `14357617`. - Ocean monument grid seed `10387313`. - Village grid seed `10387312`. - Stronghold ring `(1.25*spread + nextDouble()) * 32...
FIX: - `World.setRandomSeed(gx, gz, 14357617)` for scattered features, then biome at `chunk*16+8` decides desert/jungle/swamp. — `brainstorming\handoff.md` Scattered features (ported). - Monument: `World.setRandomSeed(gx, gz, 10387313)` + deep-ocean biome + `areBio...
FAILED: - Using the same constant for every structure, or omitting the biome gate.
VERIFY: `structures_parity` (all six structure layouts, 96 starts) green per docs.
### WORLDGEN-007 - Block id / metadata traps (documented transcription errors)
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: Any 1.8.9 id/meta transcription.
CAUSE: Human transcription of numeric ids/metas. — `staging\_audit\brainstorming.md` §M.
FIX: - "Dump tables from the live game" (`BlockTableOracle`, `MaterialTableOracle`, `BiomeDecorTableOracle`) rather than transcribing. — `staging\_audit\brainstorming.md` §N. - Use `javap`/bytecode as truth when mapped names are ambiguous. — §N.
FAILED: - `stone_stairs` transcribed as 109; actually 67. — §G. - `BlockSilverfish.EnumType.STONEBRICK` meta 0; actually 2. — §G. - White wool meta 0; actually 15. — §G. - Torch ...
VERIFY: Each listed trap was corrected to a parity-green state per the session log.
### WORLDGEN-008 - Bug-for-bug worldgen vs "fixing implementation defects" (unresolved policy tension)
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: Language/runtime rewrites of worldgen.
CAUSE: The project's own documents state two conflicting policies. — `staging\_audit\brainstorming.md` §P7.
FIX: Not resolved in the documentation. For a porting framework, the safe default is to treat seed-visible worldgen as bug-for-bug and confine any fix to a registered, opt-in deviation (the project's Deviation Registry is currently empty). — `staging\_audit\brainst...
FAILED: 
VERIFY: No resolution documented.
### WORLDGEN-009 - Structure phases: registration writes no blocks; `populate` writes on a different RNG stream
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: 1.8.9 structure generation.
CAUSE: `provideChunk` only *registers* structures; blocks come from `populate` → `generateStructure` → `addComponentParts`, which uses a **different** RNG stream (`rand.setSeed(worldSeed)`, then two `nextLong()/2*2+1` draws, then `x*a + z*b ^ seed`). — `staging\_audi...
FIX: - Treat layout and placement as independently testable; `generateStructure`'s box is `(chunk << 4) + 8` (a start is reported by a *neighbouring* chunk). — `brainstorming\handoff.md` Structure phases / Scattered features. - `MapGenStructure.generateStructure`'s...
FAILED: - Testing structure blocks against the chunk-generation output. - Importing layout RNG state into the placement pass.
VERIFY: `structures_parity` and per-structure placement harnesses green per docs.
### WORLDGEN-010 - Mesa cache: `Random(0)` per-world noise, one seed per JVM
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: Mesa generation parity.
CAUSE: "`BiomeGenMesa` caches its per-world noise on first use with the *previous* `field_150622_aD` (0 on a fresh JVM), so `aE`/`aF` come from `Random(0)`." — `brainstorming\handoff.md` Mesa cache quirk. `func_150619_a`'s orange-band loop increments the index by `ne...
FIX: - Run **one seed per JVM** for the Mesa per-world cache; `TerrainOracle` does this. — `brainstorming\handoff.md` Mesa cache quirk. - Reproduce `func_150619_a`'s orange-loop `nextInt(5)+2` step. — `staging\_audit\brainstorming.md` §K.1.
FAILED: - Running multiple seeds per JVM in the oracle and expecting one canonical cache state.
VERIFY: Documented; `TerrainOracle` one-per-JVM workaround described.
### WORLDGEN-011 - `MathHelper.SIN_TABLE` is fdlibm; `f64::sin` differs at `PI` (index 32768)
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: Any worldgen math port to a non-Java runtime.
CAUSE: "the table was built with Rust's `f64::sin`, which on this target mis-reduces exactly at `PI` (returns 1.2246064e-16 vs Java fdlibm's 1.2246469e-16). Only index 32768 differed; `MathHelper.sin` lookups near `PI` (the `WorldGenMinable` ellipsoid at `t -> 1`) fl...
FIX: - Pin the differing `SIN_TABLE` entry; compare an FNV-1a hash of the **whole** 65536-entry `MathHelper.SIN_TABLE` (read from the game by reflection). — same heading. - `nextGaussian` needs Java `StrictMath.log` (fdlibm) via `jmath`; `MathHelper.atan2` (fdlibm ...
FAILED: - Assuming the host math library's `sin` is bit-identical to Java `MathHelper` (fdlibm).
VERIFY: `math_parity` compares the full table hash; parity-green per docs. The sin table was "a latent bug, not the cause of the residual 1-block ore diff".
### WORLDGEN-012 - Biome array is a linear copy at `x + z*16`; `worldgen_parity` compares pre-decoration
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: 1.8.9 chunk serialization/biome.
CAUSE: "the chunk **biome array** is a *linear* copy of that same (non-transposed) array, `(byte) biomeID`, index `x + z*16`." — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` line 213 area.
FIX: - Store a linear `(byte) biomeID` array at `x + z*16`. - `worldgen_parity` compares the **pre-decoration** `provideChunk` chunk; Gate C waits for structures + decoration. — `brainstorming\handoff.md` Height map/biome array notes.
FAILED: - Assuming the biome array shares the surface pass's transposed indexing.
VERIFY: Session 8; `worldgen_parity` green per docs.
### WORLDGEN-013 - Village `sizeable` rule, `RightTurn`→`LeftTurn` quirk, and placement order-dependence
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: 1.8.9 village generation.
CAUSE: - "Villages require `StructureStart::sizeable` (>2 non-road pieces); `RightTurn` weight produces a `LeftTurn` (SHRT never produced)." — `staging\_audit\brainstorming.md` §K.1. - A piece caches `HPos` (average ground level, `seaLevel + 1` = 64) on the first pas...
FIX: - Mirror `isSizeableStructure` (>2 non-road pieces) and the `RightTurn`→`LeftTurn` dispatch. — same headings. - The port uses a fixed pass order; one fixture compares against the oracle in that order, the other three require forward==reverse. — `brainstorming\...
FAILED: - Expecting `SHRT` ("straight right turn") to be produced. - Assuming village placement is order-independent.
VERIFY: `village_placement_parity` (4 fixtures × 6 chunks, 2,059 blocks) green per docs; 12/13 piece kinds exercised (`Well`/`ViW` unreachable).
### WORLDGEN-014 - Nether fortress `hellRNG` is shared across chunks (not fresh per chunk)
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: 1.8.9 nether generation.
CAUSE: "`ChunkProviderHell.populate` reuses the shared `hellRNG` (not a fresh per-chunk `Random`), so `hell_populate_rand` replays `provideChunk`'s fixed draw pattern (3 `nextDouble` per column, then two short-circuited `nextInt(5)` per y) without terrain; vanilla's ...
FIX: - The corpus uses the canonical generate-then-populate sequence (the same scoping choice as the mineshaft `structureMap` order). — same heading. - `Entrance`'s `forceBlockUpdateTick(flowing_lava)` is block-update semantics — the port writes the lava and the or...
FAILED: - Modelling the fortress pass as a fresh per-chunk `Random`.
VERIFY: `nether_placement_parity` (3 seeds × 6 chunks, 10,531 blocks) green per docs; 15 piece kinds exercised. Nether terrain unported — synthetic base used.
### WORLDGEN-015 - Oracle / parity-harness methodology (Java oracle vs port probe)
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: Any deterministic worldgen port.
CAUSE: Not a bug; recorded as reusable methodology.
FIX: - "The **oracle** always runs the real jars, never the decompiled source." — `plan.md` §5 / `oracle\README.md`. - Harness shape: "a Java oracle against the game, a Rust probe against us, compared." — `docs\PHILOSOPHY.md` §2. - Determinism: "fixed seeds, fixed ...
FAILED: - Reading decompiled source as the oracle ("The **oracle** always runs the real jars, never the decompiled source."). — `staging\_audit\brainstorming.md` §J.
VERIFY: 19 harnesses reported green (`README.md` §Status; `handoff.md` `## How to verify`); the audit did not re-run them.
### WORLDGEN-016 - Residual worldgen gaps: `onBlockAdded`, lava-spring cascade, 1-block ore edge
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: Full-chunk mismatch debugging.
CAUSE: - `onBlockAdded` not ported: "`Chunk.setBlockState` ends by calling `Block.onBlockAdded`, so vanilla reshapes each placed rail (`BlockRailBase.updateState`) and drops an unsupported torch (`BlockTorch.checkForDrop` → `setBlockToAir`)." — `brainstorming\handoff...
FIX: - Keep the exact chunks (8 × 3 seeds) and list excluded chunks explicitly; close the gaps by porting the block-update subsystem (`tick_parity`). — `brainstorming\handoff.md` `## Open threads / decisions` bullet "`populate` stages + full driver (session 32)".
FAILED: - Silently dropping the differing chunks from the corpus (the project instead lists them explicitly).
VERIFY: The gaps are documented; `populate_parity` is green except these excluded chunks.
### WORLDGEN-017 - Extra Utilities Ender Lily: End-dimension worldgen + dungeon loot
MOD: Extra Utilities (RWTema), 1.2.12
ORIG: 1.7.10 | TARGET: 1.8.9
UNIV: Mod crops/plants with dimension worldgen.
CAUSE: N/A (feature port; changes are API-level).
FIX: - End-dimension worldgen: mature lilies on end stone (plus dungeon chest loot 1-5, 0.03). — same heading. - `getSeedItem/getCropItem` → `getSeed/getCrop`; `canFertilize/shouldFertilize/fertilize` → `canGrow/canUseBonemeal/grow(World,Random,BlockPos,state)`; ag...
FAILED: - `BlockBush.canPlaceBlockAt` in 1.8.9 demands `canSustainPlant`; the first attempt called `super`, which still hit `BlockBush` — fixed to test replaceability directly. —...
VERIFY: "User-verified in game: ... lilies plant/grow/pearl on end stone + wild End generation". — `extrautilities-1.8.9\PORTING_LOG.md` `### Tests` (M10).
### WORLDGEN-018 - Actually Additions worldgen: lush caves (cascading) and black quartz ore
MOD: Actually Additions
ORIG: 1.11.2 (r110); fork base 1.8.9 r26 | TARGET: 1.8.9
UNIV: Mod worldgen that must not force neighbour chunk generation.
CAUSE: Upstream changelog records "Fixed cascading world gen caused by lush caves and plants" and "Fixed recursive chunk generation with lush caves (Barteks2x)" and "Fixed a crash that sometimes occured when lush caves tried to generate through loot chests". — `Actua...
FIX: - Port the *fixed* 1.11.2 (r110) behaviour as the behavioural authority (`PORT_PLAN.md` M7 acceptance: "/summon actuallyadditions:worm; worms spawn from worm item use; lush caves generate ..."). — `actually additions\PORTING\PORT_PLAN.md` M7. - Ore/world items...
FAILED: - Worldgen that triggers chunk generation while generating a chunk (cascading/recursive generation); upstream fixed this.
VERIFY: M7 "World (worm, lush caves, villages)" is **not started** at the audited state (`PORTING_STATUS.md`); no worldgen port verification exists.
### WORLDGEN-019 - BuildCraft oil/spring world generation and oil-field biomes
MOD: BuildCraft 3.7.4
ORIG: 1.5.2 (Forge 7.8.1.738) | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Mod worldgen adding biomes on 1.8.9.
CAUSE: 1.5.2 allocates biome ids numerically; 1.8.9 uses a biome registry, so source defaults 160/161 collide with registered biome ids. — `staging\_audit\buildcraft.md` §K.4; `API_DELTA.md` item 8.
FIX: - Register biomes by name; relocate defaults 160/161 → 126/127 with write-back of the effective ID to config. — `BuildCraft porting\...\API_DELTA.md` item 8; `FEATURE_LEDGER.md` row "Oil-field biomes ... default 126/127 with relocation". - Water springs: 2.5% ...
FAILED: - Keeping the numeric biome ids.
VERIFY: Slice 3 "accepted 2026-10-26" / user client test PASS (`TEST_MATRIX.md` S3-C5). The "surfaceDeviation bug preserved" is an intentional preserved source bug.
### WORLDGEN-020 - `nextGaussian`/`MathHelper.atan2` deferred (fdlibm dependency) + precision caveats
MOD: Vanilla Minecraft (studied by `brainstorming`)
ORIG:  | TARGET: 
UNIV: Math-sensitive worldgen ports.
CAUSE: "`nextGaussian` needs Java `StrictMath.log` (fdlibm) via `jmath` — same reason Horizon defers it. `MathHelper.atan2` (fdlibm tables) is also deferred until entity physics." — `brainstorming\handoff.md` Open threads.
FIX: - Defer until the fdlibm-equivalent implementation exists (or pin the differing entries). - Stronghold ring: the ring uses Java `Math.cos`/`Math.sin` (fdlibm); the port uses Rust's `f64::cos`/`sin`, "which is exact for the corpus (a 1-ULP difference could only...
FAILED: - Using the host language's `log`/`atan2`/`cos`/`sin` and assuming bit-equality.
VERIFY: Stronghold corpus parity `forward==reverse` (8,430 blocks) green per docs; the `f64::cos/sin` exactness is stated as an **assumption** (`staging\_audit\brainstorming.md` §O).

########## FILE: 12_vanilla_api_traps.md ##########
### API-001 - 1.8.9 Forge mod id is capital-`Forge`; dependency lookup is case-sensitive
MOD: Baubles
ORIG: 1.12.2 (Baubles 1.5.2) | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (any 1.8.9 mod declaring a Forge dependency).
CAUSE: The dependency string used lowercase `"forge"` (copied from the 1.12.2 source, where the id is lowercase). On 1.8.9 the Forge mod id is capital-`Forge` (`ForgeModContainer` sets `meta.modId = "Forge"`), and the requirements lookup is **case-sensitive** (verifi...
FIX: `dependencies = "required-after:Forge@[11.15.1.2318,);"`.
FAILED: `dependencies = "required-after:forge@[11.15.1.2318,);"` (lowercase).
VERIFY: Runtime: after the fix "Rebuilt GREEN … Prism copy hash identical"; the prior state was a live load failure. `BUILD_VERIFIED` with an observed runtime load failure before the fix.
### API-002 - No `ItemStack.isEmpty()` and no `ItemStack.EMPTY`; empty slots are `null`
MOD: 
ORIG: 1.12.2 / 1.11.2 / 1.10.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (every 1.9+→1.8.9 port touching inventory code).
CAUSE: These methods/constant were added after 1.8.9. `ItemStack` carries a public `int stackSize` field instead. Empty is represented by `null`.
FIX: Null-check the fetched stack; use `stack == null || stack.stackSize <= 0` for the emptiness test (Actually Additions' fork exposes `StackUtil.isStackEmpty`); store/return `null` for empty (`removeStackFromSlot`/`clear`); keep `ItemStackHandler`'s null/remainde...
FAILED: - Calling `stack.isEmpty()` / returning `ItemStack.EMPTY` / using `NonNullList<ItemStack>` — absent. - Treating a zero-size stack as a real stack: Baubles notes "1.8.9 ha...
VERIFY: `ItemStack` absence marked **V** (verified in decompiled `ItemStack.java`) in Baubles; AA/IC2 mark it verified (**V**). Baubles/AA/IC2 builds green (`BUILD_VERIFIED`). Runtime: non...
### API-003 - No `ModelRegistryEvent`; item models are bound at the end of preInit
MOD: Baubles (also Friendly Chests)
ORIG: 1.12.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for models.
CAUSE: `ModelRegistryEvent` does not exist in 1.8.9 (verified absent). The proven local pattern is to call `ModelLoader.setCustomModelResourceLocation` at the **end of preInit**.
FIX: `ModelLoader.setCustomModelResourceLocation` at the end of preInit. `ModelResourceLocation`'s package in 1.8.9 is `net.minecraft.client.resources.model` (MECHANICAL move).
FAILED: - Waiting for `ModelRegistryEvent`. - Binding in `init` (Thermal Expansion `SESSION_HANDOFF.md` §6 states `ModelLoader.setCustomModelResourceLocation` in `init` is "TOO L...
VERIFY: "verified absent; STRUCTURAL"; local proof pattern from DartCraft/drum ports. `BUILD_VERIFIED`.
### API-004 - Mod `.lang` files are keyed by the exact (case-sensitive) uppercase locale filename
MOD: Baubles (also Actually Additions)
ORIG: 1.12.2 (also 1.11.2) | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for any 1.9+→1.8.9 port shipping lowercase lang files.
CAUSE: Mod lang data is keyed by the **exact filename** (`assets/(.*)/lang/...([\w_-]+).lang`, case-sensitive), and lookup uses the current locale code, which is UPPERCASE (`en_US`). Source files were lowercase (`en_us.lang`, the 1.12+ convention), so they were injec...
FIX: Rename to uppercase region codes (e.g. `en_US.lang`, `de_DE.lang`, `zh_CN.lang`); contents unchanged.
FAILED: Shipping lowercase `en_us.lang` (copied from the 1.12+ convention).
VERIFY: Documented fix; jar verified to contain the uppercase set; "Prism copy hash identical". The raw-key symptom was the observed runtime failure; fix verification is jar-level (`BUILD_...
### API-005 - `GuiContainer.drawScreen` applies its own background dim (avoid a second `drawDefaultBackground()`)
MOD: Baubles
ORIG: 1.12.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for any port whose `drawScreen` adds an explicit background dim before `super`.
CAUSE: The port's `drawScreen` called `drawDefaultBackground()` **and** `super.drawScreen()`, as the source did. In 1.8.9 `GuiContainer.drawScreen` already dims the background itself (verified first statement of vanilla `drawScreen`), whereas 1.12's does not — so the...
FIX: Drop the explicit `drawDefaultBackground()`; `super` dims exactly once.
FAILED: Keeping the explicit `drawDefaultBackground()` alongside `super.drawScreen()`.
VERIFY: Screenshot evidence; fix "identical pixels to a vanilla container screen". Client-observed failure, fix verified by parity reasoning; not independently re-tested in the quoted entr...
### API-006 - `Minecraft.displayGuiScreen(null)` substitutes a fresh `GuiMainMenu` while `theWorld == null`
MOD: Legacy Fixer (`legacyfixer`) — a client-side 1.8.9 fix mod, not a port; upstream reference mezz/NoPotionShift
ORIG: N/A (fix project for 1.8.9; upstream reference is 1.9+) | TARGET: 1.8.9 (verified on both Forge 11.15.1.1855 and 11.15.1....
UNIV: Yes (vanilla 1.8.9 behaviour; documented as vanilla, not Forge-caused).
CAUSE: `Minecraft.displayGuiScreen(null)` **substitutes a fresh `GuiMainMenu` whenever `theWorld == null`** (`Minecraft.java:962-965`). The single-player join flow calls `displayGuiScreen(null)` twice while `theWorld == null` (existing-world: `GuiSelectWorld.java:182...
FIX: 
FAILED: - Rewriting/removing the substitution via ASM — the doc says do **not** remove it (it guarantees something renders when there is no world: startup, shutdown, disconnect r...
VERIFY: Live-test addendum `2026-09-13`: the first fix iteration was verified live ("the main-menu flash is gone"); the hold-screen necessity is documented. This record has **runtime/user ...
### API-007 - 1.8.9 has no `PotionShiftEvent`
MOD: Legacy Fixer (`legacyfixer`); upstream reference mezz/NoPotionShift `d162265` (1.9+)
ORIG: N/A (fix project for 1.8.9) | TARGET: 1.8.9 (absent in both Forge 11.15.1.1855 and 11.15.1.23...
UNIV: The absent-event fact is universal; the reflection workaround targets vanilla
CAUSE: 1.8.9 has no `PotionShiftEvent` (verified absent in both target Forge builds). Vanilla `InventoryEffectRenderer.updateActivePotionEffects` unconditionally shifts `guiLeft` to centered+60 when any `Potion.shouldRender` effect is active. Only `GuiInventory` and ...
FIX: 
FAILED: Cancelling `GuiScreenEvent.PotionShiftEvent` (1.9+ idiom) — the event does not exist. JEI took the alternate route of **dropping** its PotionShift suppression entirely (d...
VERIFY: The fix is documented; the potion-shift matrix in `1.8.9fix/docs/TESTING.md` is **blank** (`Actual:`/`Result:` empty), and `CHECKPOINTS.md` repeatedly notes "PotionShiftGuard (unte...
### API-008 - `ForgeHooks.onPickBlock` matches the hotbar by strict `isItemEqual` (item + damage) + tags
MOD: Extra Utilities
ORIG: 1.7.10 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for any block whose drops carry subtype/`damageDropped` data but whose pick stack is canonical.
CAUSE: `ForgeHooks.onPickBlock` matches the hotbar via strict `isItemEqual` (item + damage) + tags. `getPickBlock` returned `getDrops`, whose `damageDropped` preserves full block meta 0–11 (faithful 1.7.10 default semantics), while the creative tab holds damage 0 — s...
FIX: `getPickBlock` (both overloads) returns a canonical `ItemStack(itemSpike, 1, 0)` plus ench NBT if the TE is enchanted. Placement ignores damage (side-driven) and restores the enchanted state from NBT, so it is lossless. Drops keep full-meta damage.
FAILED: Returning `getDrops` (full-meta damage) from `getPickBlock`.
VERIFY: "User-verified fixed." Runtime/user-verified.
### API-009 - `Item.getRegistryName()` / `Block.getRegistryName()` return a `String` in 1.8.9 (not `ResourceLocation`)
MOD: 
ORIG: 1.10.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for ports expecting `ResourceLocation`.
CAUSE: `Item.getRegistryName()` / `Block.getRegistryName()` return a `String` in 1.8.9 (verified at `Item.java:1164`, `Block.java:2450`), not a `ResourceLocation` as in later versions/reobf names.
FIX: Wrap it: `new ResourceLocation(getRegistryName())`.
FAILED: Assigning the result directly to a `ResourceLocation` (fails in JEI's `StackHelper`, `ModIdUtil`, `CommandUtil`, `CommandUtilServer`, `ErrorUtil`, `ItemStackHelper`).
VERIFY: Verified against the 1.8.9 sources (`[V]`); JEI fixed via `fixbatch3.ps1`; `BUILD_VERIFIED` (green build).
### API-010 - Forge 1.8.9 events expose public fields, not getters
MOD: 
ORIG: 1.12.2 / 1.5.2 / 1.10.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (all 1.8.9 Forge events).
CAUSE: Forge 1.8.9 event classes store their data in public fields rather than accessor methods. Confirmed examples: `WorldEvent.world` (no `getWorld()`), `ConfigChangedEvent.modID` (no `getModID()`), `GuiOpenEvent.gui`, `PlaySoundEvent` (`name`/`sound`/`result`), `I...
FIX: Read the public field directly (`event.world`, `event.modID`, `event.gui`, `event.itemStack`, …).
FAILED: Calling the newer getters (`event.getWorld()`, `eventArgs.getModID()`, etc.).
VERIFY: Verified via `javap` in multiple ports (`[F]`/`javap` tags); builds green. `BUILD_VERIFIED`.
### API-011 - `ItemStack.stackTagCompound` is private in 1.8.9; use accessors
MOD: Thermal Expansion / CoFH (1.5.2)
ORIG: 1.5.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes.
CAUSE: 1.8.9 makes `ItemStack.stackTagCompound` **private**.
FIX: Use `hasTagCompound()`/`getTagCompound()`/`setTagCompound()`/`setTagInfo()`; the CoFH helper methods were updated accordingly ("grep-clean").
FAILED: Direct field access (`stack.stackTagCompound = …`).
VERIFY: `MECHANICAL` classification; "verified by grep". `BUILD_VERIFIED`.
### API-012 - `ICrafting.sendProgressBarUpdate` carries a `short` (16-bit truncation)
MOD: Thermal Expansion / CoFH (1.5.2); IC2 Classic (1.10.2)
ORIG: 1.5.2 / 1.10.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for any 1.8.9 GUI syncing values > 32767 through container bars.
CAUSE: `ICrafting.sendProgressBarUpdate(Container,int,int)` carries a **short** (16-bit); values above the short range truncate on the wire.
FIX: Split each value into 16-bit halves and send **capacity first** so the client never displays a clamped value. Thermal Expansion: 0=canAccess, 1+2=capacity lo/hi, 3+4=energy lo/hi, 5=processMax, 6=processRem, 7=isActive, 8=facing, 9–14=sideCache, 15=rsMode (16 ...
FAILED: Sending a full 32-bit value through one bar; reading it back as the intended full value.
VERIFY: Thermal Expansion: "harness-verified at 120000 RF" (runtime/harness). IC2: fixes recorded in slice notes; `BUILD_VERIFIED`.
### API-013 - `World.getWorldTime()` is time-of-day; `getTotalWorldTime()` is monotonic (cross-reference)
MOD: BuildCraft (also Thermal Expansion/CoFH)
ORIG: 1.5.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for interval/timer code.
CAUSE: In 1.5.2 `World.getWorldTime()` was the ever-increasing total world time. 1.8.9 splits it: `getWorldTime()` is time-of-day (`WorldInfo.worldTime`, 0..23999, frozen when `doDaylightCycle` is off), while `getTotalWorldTime()` is monotonic.
FIX: Use `getTotalWorldTime()` for intervals/deltas. BuildCraft ported the 1.8 `SafeTimeTracker` API using `getTotalWorldTime()` for `markTimeIfDelay`/`markTime`; `TilePump` uses `getTotalWorldTime() % 100`.
FAILED: Using `getWorldTime()` where total time is meant (hit `SafeTimeTracker`, `TilePump`, and `PipeTransportPower.step()` in BuildCraft; machine ticking in Thermal Expansion).
VERIFY: BuildCraft: ported from the 1.8 BuildCraft reference; the failure was observed as stopped sync. Thermal Expansion `S1-D8` recorded. `BUILD_VERIFIED` incl. smoke references.
### API-014 - `GuiContainer` / `GuiButton` / `Slot` 1.8.9 surface differences
MOD: Baubles (also IC2 Classic)
ORIG: 1.12.2 / 1.10.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for GUI-heavy ports.
CAUSE: 1.8.9 differences: - `GuiContainer` has no `getGuiLeft`/`getGuiTop` (protected fields `guiLeft`/`guiTop` / `field_147003_i`/`field_147009_r` only) and no `renderHoveredToolTip` (the hovered-slot tooltip is already rendered inside `super.drawScreen`). - `GuiBut...
FIX: Read protected fields via `ReflectionHelper` with verified stable_22 names for `getGuiLeft`/`getGuiTop` (both `GuiBaublesButton` and the source already use reflection for `oldMouseX`); drop the redundant `renderHoveredToolTip()` call; use the 3-arg `drawButton...
FAILED: Calling the newer getters/arities (`getGuiLeft()`, 4-arg `drawButton`, treating `onPickupFromSlot` as returning `ItemStack`).
VERIFY: Baubles: "Compile caught one memory error: 1.8.9 `Slot.onPickupFromSlot` returns void (not ItemStack) - fixed and rebuilt (evidence-beats-memory applied)"; `javap` two-direction re...
### API-015 - Physical vs logical side: `FMLCommonHandler.getSide()` is physical; use `getEffectiveSide()` in single-player
MOD: Applied Energistics 1 (also IC2 Classic)
ORIG: 1.5.2 / 1.10.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes (any side-gated logic).
CAUSE: `FMLCommonHandler.getSide()` returns the **physical** side. In single-player, code can execute on the integrated server yet see the client physical side (or vice versa). The thread-based `getEffectiveSide()` distinguishes the actual effective side.
FIX: Use `FMLCommonHandler.instance().getEffectiveSide()` (thread-based: `"Server thread"`/`"Netty Server IO*"` → SERVER). IC2 implemented it as `!isSimulating()` (source semantics).
FAILED: - Using `getSide()` for side-dependent gate logic. - A constant `true` in `PlatformClient` for `isRendering()` (IC2): "A constant `true` in `PlatformClient` breaks single...
VERIFY: AE: "Root-cause fix 3b-4" (single-player grid formed after the fix). IC2: "verified via internal test + `javap` (Slice 1c rev2)". Runtime evidence exists.
### API-016 - 1.9+ text / potion / mob-effect constants were renamed
MOD: 
ORIG: 1.10.2 / 1.11.2 / 1.12.2 | TARGET: 1.8.9 (Forge 11.15.1.2318)
UNIV: Yes for 1.9+→1.8.9 ports.
CAUSE: 1.8.9 predates the 1.9+ initialisation classes: - `ITextComponent` → `IChatComponent`; `TextComponentString` → `ChatComponentText`; `TextComponentTranslation` → `ChatComponentTranslation`; `TextFormatting` → `EnumChatFormatting`; `entity.sendMessage(ITextCompo...
FIX: Use the 1.8.9 counterparts above; for `NAUSEA` use `Potion.confusion` and log it as a deviation.
FAILED: Importing/using the 1.9+ classes directly.
VERIFY: All marked `[V]`/`V` (verified against 1.8.9 sources/decompiled trees) in the deltas; builds green. `BUILD_VERIFIED`.

