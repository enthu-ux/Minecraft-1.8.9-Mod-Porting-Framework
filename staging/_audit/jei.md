# JEI Port Documentation Audit

- **Audit type:** Read-only documentation audit. No existing file was modified, moved, renamed, or deleted. This report is the only file written.
- **Audit date:** 2026-12-04
- **Subject:** JustEnoughItems (JEI) 1.10.2 → 1.8.9 port, documentation set under `JEI/PORTING/` plus upstream mod docs.
- **Paths are relative to:** `C:\Users\wassi\Desktop\minecraft mods`
- **Ground rules applied:** No completeness assumed from claims; proposed ≠ verified; solutions are not assumed to transfer; nothing invented; contradictions are reported, not resolved; `NOT STATED` used where absent. Every finding is cited with path + heading.

> **Evidence caveat up front:** Two distinct bodies of runtime evidence exist. `JEI/PORTING/evidence/runClient.log` and `runServer.log` are the **Phase 0 scaffold** runs (log line: `JEI 1.8.9 scaffold alive: toolchain proof only.`). `runClient1.log` and `runServer1.log` are the post-port runs. The machine-generated `run/logs/fml-server-latest.log` and `run/logs/latest.log` corroborate the post-port runs. A release-jar test in Prism is **NOT** evidenced (see §E, §J, §O).

---

## A. Document Inventory Table

### A.1 Primary documentation (`*.md`)

| Path (relative to "minecraft mods") | Purpose / type | Size | Notes |
|---|---|---|---|
| `JEI\PORTING\API_DELTA.md` | Phase 2 API delta: 1.10.2 symbol → 1.8.9 replacement, 25 missing types. Headings: `# API_DELTA.md — Phase 2 final (2026-10-09)`, `## A. Type-level resolutions (all 25 missing)`, `## B. Member-level P0/P1 resolutions`, `## C. Event buses`, `## D. Remaining slice-time verifications`, `## Gate check`. | 14,726 B | Core adaptation reference; claims status `VERIFIED` per item. |
| `JEI\PORTING\ASSUMPTIONS.md` | Numbered list of 11 inferred assumptions. Heading: `# ASSUMPTIONS.md`. | 2,894 B | States all inferred 2026-10-09; `None changes architecture.` |
| `JEI\PORTING\FEATURE_LEDGER.md` | Feature ledger F00–F20 with strategy + status; dependency audit; risks. Headings: `# FEATURE_LEDGER.md — Phase 1 final (2026-10-09)`, `## Rows`, `## Explicitly absent`, `## Dependency audit`, `## Top 5 risks`, `## Gate check`. | 18,353 B | Every row status flipped to `implemented (batch S1-S6 2026-10-09, uncommitted, client-verified by user)`. |
| `JEI\PORTING\PORT_PLAN.md` | Slice plan S1–S7 with scope/risk/acceptance. Headings: `# PORT_PLAN.md — Phase 3 final (2026-10-09)`, `## Slice 1` … `## Slice 7`, `## Coverage statement (Phase 3 gate)`. | 6,940 B | Written as future tense; S1–S6 later implemented. |
| `JEI\PORTING\PORTING_LOG.md` | Implementation log, tests, deviations, remaining work. Headings: `# PORTING_LOG.md — batch S1–S6 (2026-10-09)`, `## What was done (per slice)`, `## Tests`, `## Behavioral deviations`, `## Remaining / not done`. | 4,665 B | Key claims: `99 errors → 0`, full build GREEN, jar 467 KB. |
| `JEI\PORTING\STATE.md` | Mission parameters + current phase + gates + next action. Headings: `# STATE.md — JEI 3.14.8 (1.10.2) → 1.8.9 port`, `## Mission parameters (filled, §0)`, `## Current phase`, `## Gates passed`, `## Notes / deviations from earlier assumptions`, `## Next action`, `## Blockers`. | 4,288 B | Single source of mission facts. |
| `JEI\PORTING\TEST_MATRIX.md` | Row-by-row test plan/status. Heading: `# TEST_MATRIX.md — Phase 3 final (2026-10-09)`, plus `Global gates (slice 7, §Phase 5)`. | 4,334 B | **All 26 rows are `untested`.** |
| `JEI\JustEnoughItems-1.10\README.md` | Upstream mod readme. Heading: `# [JustEnoughItems (JEI)]`. | 837 B | States JEI is an item/recipe viewer, `not a coremod, no dependencies other than Forge`. |
| `JEI\JustEnoughItems-1.10\.github\ISSUE_TEMPLATE.md` | Upstream issue template. | 406 B | Suggestions/issues guidance only. |

### A.2 Evidence artifacts (data dumps, scripts, logs) — purposes summarized, not dumped

| Path (relative to "minecraft mods") | Purpose / type | Size | Notes |
|---|---|---|---|
| `JEI\PORTING\evidence\import-surface.txt` | Frequency table of source imports (82× `ItemStack`, 58× `Minecraft`, …). Phase 1 input. | 13,895 B | Header counts distinct imports; STATE calls it "182 distinct imports". |
| `JEI\PORTING\evidence\special-api.txt` | `Filename / LineNumber / Line` grep dump of special-API call sites (KeyBindings, SoundEvents, ItemHandlerHelper, FakeClientPlayer/World, creative tabs, etc.). Phase 1 input. | 17,327 B | Used to justify "explicitly absent" claims. |
| `JEI\PORTING\evidence\types-check.txt` | Result of `check-types.ps1`: one `type | PRESENT/MISSING` line per checked MC/Forge type. | 12,455 B | 176 lines: 148 `PRESENT`, 25 `MISSING`, 3 LWJGL-bundled. |
| `JEI\PORTING\evidence\check-types.ps1` | Script: checks every `net.minecraft*`/`net.minecraftforge*`/`org.lwjgl*` import resolves against `JEI-1.8.9/reference/mc-sources`; writes `types-check.txt`. | 1,515 B | Explains `LWJGL-BUNDLED (verify at compile)`. |
| `JEI\PORTING\evidence\check-coverage.ps1` | Script: verifies every source `.java` + resource is named in `FEATURE_LEDGER.md`; prints `COVERAGE-OK`. | 1,200 B | Produces `java-covered=NNN/NNN` and `res-covered=NNN/NNN`. |
| `JEI\PORTING\evidence\sum-errors.ps1` | Script: summarizes javac errors per file from a gradle log. | 756 B | Support tooling. |
| `JEI\PORTING\evidence\bulk-rename.ps1` | Script: batch mechanical renames (A01–A25 token replacements). | 3,842 B | Cites A-codes from API_DELTA. |
| `JEI\PORTING\evidence\fixbatch2.ps1` | Script: post-compile fixes (strip `@MethodsReturnNonnullByDefault`, event fields, `isRunningOnMac`, `getChatStyle`, `Property.comment`, `CommandEvent.exception`). | 1,400 B | Directly tied to compile1 errors. |
| `JEI\PORTING\evidence\fixbatch3.ps1` | Script: `getRegistryName` String→ResourceLocation wrap; NBTBase cast. | 689 B | Directly tied to compile1 errors. |
| `JEI\PORTING\evidence\flip-status.ps1` | Script: flips `| not-started |` → `| implemented (batch S1-S6 2026-10-09, uncommitted, client-verified by user) |` in `FEATURE_LEDGER.md`. | 361 B | Evidence that ledger status was machine-flipped. |
| `JEI\PORTING\evidence\build1.log` | Phase 0/1 `build --offline` output: `BUILD SUCCESSFUL`. | 4,558 B | Shows `:reobfJar`, `:retromapReplacedMain`, `:sourceJar`. |
| `JEI\PORTING\evidence\build2.log` | Later `build --offline` output: `BUILD SUCCESSFUL`. | 4,594 B | Same task graph. |
| `JEI\PORTING\evidence\compile1.log` … `compile5.log` | Iterative `compileJava --offline` outputs. compile1=**99 errors**/BUILD FAILED; compile2=4 errors; compile3=1; compile4=1; compile5=`BUILD SUCCESSFUL`. | 30,357 / 3,520 / 2,500 / 5,082 / 3,764 B | Primary bug-fix trail. |
| `JEI\PORTING\evidence\empty-build.log` | Empty @Mod scaffold build: `BUILD SUCCESSFUL`. | 1,463 B | Phase 0 proof. |
| `JEI\PORTING\evidence\setupDecompWorkspace.log` | `setupDecompWorkspace` output: `BUILD SUCCESSFUL`. | 1,340 B | Phase 0 toolchain proof. |
| `JEI\PORTING\evidence\runClient.log` / `runServer.log` | Phase 0 scaffold client/server runs. | 13,515 / 13,639 B | Contain `JEI 1.8.9 scaffold alive: toolchain proof only.` |
| `JEI\PORTING\evidence\runClient1.log` / `runServer1.log` | Post-port client/server runs (19:17 / 19:05). | 13,696 / 3,681 B | runClient1 shows `Starting JEI`/`Finished Starting JEI`; runServer1.log itself is truncated and shows log4j appender errors + `BUILD SUCCESSFUL` only. |

### A.3 Listed as noise (excluded from doc set)

- **Licenses / legal txt:** `JEI\JustEnoughItems-1.10\LICENSE.txt` (MIT), `JEI\JEI-1.8.9\reference\mc-sources\lgpl-3.0.txt`, `JEI\JEI-1.8.9\reference\mc-sources\assets\forge\lang\README.txt`.
- **Minecraft reference prose txt:** `…\mc-sources\assets\minecraft\texts\credits.txt`, `end.txt`, `splashes.txt`.
- **Build/runtime generated txt:** `JEI\JEI-1.8.9\build\tmp\retromapReplacedMain\rangelog*.txt` (all 0 B), `JEI\JEI-1.8.9\run\eula.txt`, `JEI\JEI-1.8.9\run\options.txt`.
- **Java / Gradle / config:** all `*.java`, `build.gradle`, `gradle.properties`, `gradlew`, `gradlew.bat`, `settings.gradle`, `gradle\wrapper\*`, `jei_at.cfg`, `mcmod.info`.
- **Textures / lang:** all `*.png`, all `*.lang`.
- **Reference sources:** `JEI\JEI-1.8.9\reference\mc-sources\**` (2,171 `.java` + assets, cited by docs as the 1.8.9 API authority).

### A.4 JEI-1.8.9 documentation

`JEI\JEI-1.8.9\` contains **no prose documentation** (no `*.md`, no README, no prose `*.txt`). Root files are `build.gradle`, `gradle.properties`, `gradlew`, `gradlew.bat`, `settings.gradle`. Its `src\main\resources\mcmod.info` is a manifest, not a document, and still contains unresolved placeholders `"version": "${version}"`, `"mcversion": "${mcversion}"`.

---

## B. Mod Facts

| Fact | Value | Citation (exact) |
|---|---|---|
| Mod name / ID | `JustEnoughItems / JEI` (uppercase, preserved) | `JEI\PORTING\STATE.md`, `## Mission parameters (filled, §0)`, row `MOD_NAME / MOD_ID`: "JustEnoughItems / `JEI` (uppercase, preserved)". |
| Mod type | "Item and Recipe viewing mod with a focus on stability, performance, and ease of use." | `JEI\JustEnoughItems-1.10\README.md`, `# [JustEnoughItems (JEI)]`. |
| Original MC version | 1.10.2 | `JEI\PORTING\STATE.md`, `## Mission parameters`, row `SOURCE_VERSION (A)`: "1.10.2 (Forge 12.18.3.2254, MCP snapshot_20161111)". Corroborated by `JEI\JustEnoughItems-1.10\gradle.properties` (`mcversion=1.10.2`, `forgeversion=12.18.3.2254`, `mcp_mappings=snapshot_20161111`). |
| Target MC version | 1.8.9 | `JEI\PORTING\STATE.md`, `## Mission parameters`, row `TARGET`: "MC 1.8.9, Forge 11.15.1.2318, MCP stable_22, JDK 8, FG 2.1, Gradle 2.7". Corroborated by `JEI\JEI-1.8.9\gradle.properties` (`mcversion=1.8.9`). |
| Upstream source version | JEI 3.14.8 | `JEI\PORTING\PORTING_LOG.md`, `# PORTING_LOG.md — batch S1–S6 (2026-10-09)`: "Source: JEI 3.14.8 (1.10.2)." Corroborated by `JEI\JustEnoughItems-1.10\gradle.properties` (`version_major=3`, `version_minor=14`, `version_patch=8`). |
| Port class | CLASS B — backport | `JEI\PORTING\STATE.md`, `## Mission parameters`, row `CLASS`: "**B — backport** (confirmed Phase 1)." |
| Source size | 242 `.java` files | `JEI\PORTING\ASSUMPTIONS.md`, item 1: "Verified: 242 .java files, resources, AT, mcmod.info, LICENSE.txt." (Filesystem count confirms 242.) |
| License / permission | MIT (Copyright (c) 2014-2015 mezz), porting permitted, no relicense | `JEI\PORTING\STATE.md`, `## Mission parameters`, row `LICENSE / PERMISSION`: "MIT (Copyright (c) 2014-2015 mezz). Permits modification/redistribution with notice. **CLEARED.**" |

### B.1 PORT STATUS — exact quotes per claim

| Claim | Exact quote | File + heading |
|---|---|---|
| Implemented, uncommitted | "**Phase 4 batch S1–S6: IMPLEMENTED, UNCOMMITTED (2026-10-09).**" | `JEI\PORTING\STATE.md`, `## Current phase` |
| Ported per API_DELTA, build green | "All 242 files ported per API_DELTA; `compileJava`/`build --offline` GREEN (reobf `jei_1.8.9-3.14.8.jar`, 467 KB, zero javac warnings); dedicated server loads JEI cleanly; client user-tested OK. Ledger rows flipped to implemented. Slice 7 explicitly excluded." | `JEI\PORTING\STATE.md`, `## Current phase` |
| Awaiting commit approval | "AWAITING USER APPROVAL to commit (per §37 — no commit without approval; no git repo exists yet in JEI-1.8.9…)" | `JEI\PORTING\STATE.md`, `## Next action` |
| Slice 7 excluded | "- Slice 7 (excluded by instruction): log audit pass, asset linter, release-jar Prism test, docs (ARCHITECTURE/FEATURES/RENDERING/DEPENDENCIES/CHANGELOG/PORTING_NOTES), FINAL_REPORT, commit." | `JEI\PORTING\PORTING_LOG.md`, `## Remaining / not done` |
| MP transfer/cheat unverified | "MP transfer/cheat paths UNVERIFIED — flagged for slice 7 or user MP test)." | `JEI\PORTING\PORTING_LOG.md`, `## Remaining / not done` |
| No commit, no git repo | "No commit made (§37 — awaiting explicit approval). No probes added. No git repo initialized in JEI-1.8.9." | `JEI\PORTING\PORTING_LOG.md`, `## Remaining / not done` |
| Row statuses | "implemented (batch S1-S6 2026-10-09, uncommitted, client-verified by user)" | `JEI\PORTING\FEATURE_LEDGER.md`, `## Rows` (every row) |
| No blockers | "None." | `JEI\PORTING\STATE.md`, `## Blockers` |

**Independent corroboration found (not from PORTING docs):** `JEI\JEI-1.8.9\build\libs\jei_1.8.9-3.14.8.jar` exists at **467,304 bytes**; `JEI\JEI-1.8.9\run\logs\latest.log` (timestamp 19:17, matches `runClient1.log`) contains `Starting JEI...`, `Registering plugin: mezz.jei.plugins.vanilla.VanillaPlugin`, `Finished Starting JEI in 1027 ms`; `run\logs\fml-server-latest.log` (19:05, matches `runServer1.log`) contains the full JEI server lifecycle (`FMLConstructionEvent` … `FMLServerStoppedEvent`) and `Forge Mod Loader has successfully loaded 4 mods`.

---

## C. Implemented Subsystems

All items below are asserted implemented by `JEI\PORTING\PORTING_LOG.md`, `## What was done (per slice)` and `JEI\PORTING\FEATURE_LEDGER.md`, `## Rows`; status is a **document claim**, not independently re-derived here.

- **Scaffold / lifecycle / config / keybinds / resources / AT** (F00/F01/F05/F20) — `PORTING_LOG.md`, `## What was done (per slice)`, S1.
- **Public API surface + utils + color utils** (F04/F18/F19) — S2.
- **Startup wiring + ingredient registries + vanilla ingredients + internal plugins** (F02/F03/F16/F17) — S3.
- **Overlay GUI + batched renderer + input/search** (F06/F07/F09) — S4.
- **Recipe GUI + crafting + furnace + brewing reimplementation** (F08/F13/F14/F15) — S5.
- **Network + recipe transfer + cheat path** (F10/F11/F12) — S6.
- **Compiler evidence:** 99 → 0 errors across `compile1.log`…`compile5.log`; `compile5.log` = `BUILD SUCCESSFUL`.
- **Runtime evidence (client):** `run\logs\latest.log` = JEI discovers/registers `VanillaPlugin` and `JEIInternalPlugin`, builds recipe registry/item filter/runtime, `Finished Starting JEI`.
- **Runtime evidence (server):** `run\logs\fml-server-latest.log` = JEI reaches `FMLLoadCompleteEvent`, `FMLServerStartedEvent`, `FMLServerStoppedEvent`; `Found 7 rules from AccessTransformer mod jar file … jei_at.cfg`.

---

## D. Completed Milestones

| Milestone | Status per docs | Citation |
|---|---|---|
| Phase 0 — toolchain/offline scaffold | Passed | `JEI\PORTING\STATE.md`, `## Gates passed`, bullet **Phase 0** ("set up **offline with zero downloads**; empty @Mod builds + reobfuscates…"); evidence `setupDecompWorkspace.log`, `empty-build.log`, `runClient.log`, `runServer.log`. |
| Phase 1 — surface + special API + coverage | Passed | `STATE.md`, `## Gates passed`, bullet **Phase 1** ("182 distinct imports… COVERAGE-OK… every row has a strategy"). |
| Phase 2 — type resolution + buses + AT | Passed | `STATE.md`, `## Gates passed`, bullet **Phase 2** ("151/176 present… all 25 missing types resolved (A01–A25)… event buses confirmed UNIFIED… AT re-derived (4 entries verbatim, 2 RenderItem entries repathed…"). |
| S1–S6 implementation | Claimed implemented, uncommitted | `STATE.md`, `## Current phase`; `PORTING_LOG.md`, `## What was done (per slice)`. |
| Build green / reobf jar | Claimed green | `PORTING_LOG.md`, `## Tests` ("Full `build --offline` GREEN, reobf `jei_1.8.9-3.14.8.jar` (467 KB)"); evidence `build1.log`, `build2.log`, `compile5.log`. |
| Dedicated-server load | Claimed clean | `STATE.md`, `## Current phase` ("dedicated server loads JEI cleanly"); corroborated by `run\logs\fml-server-latest.log`. |
| Client user test | Claimed OK (user-reported) | `PORTING_LOG.md`, `## Tests` ("Client: user-tested, works fine (per user 2026-10-09; no further client probing per instruction)"). |

---

## E. Remaining / Incomplete Milestones

- **Slice 7 fully outstanding** — `JEI\PORTING\PORTING_LOG.md`, `## Remaining / not done`: "Slice 7 (excluded by instruction): log audit pass, asset linter, release-jar Prism test, docs (ARCHITECTURE/FEATURES/RENDERING/DEPENDENCIES/CHANGELOG/PORTING_NOTES), FINAL_REPORT, commit."
- **MP recipe-transfer / cheat paths unverified** — `PORTING_LOG.md`, `## Remaining / not done`: "MP transfer/cheat paths UNVERIFIED".
- **Commit not made; git not initialized** — `PORTING_LOG.md`, `## Remaining / not done`; `STATE.md`, `## Next action`.
- **Slide-time L-risk verifications partially outstanding** — `API_DELTA.md`, `## D. Remaining slice-time verifications`: e.g., "transfer slot indices in-game"; `PORTING_LOG.md` says `FurnaceRecipes.getSmeltingList` "compiled OK", `HoverChecker/GuiUtils members (compile-verified)`.
- **TEST_MATRIX has no passing rows** — `JEI\PORTING\TEST_MATRIX.md`, table: every row status is `untested`; `Global gates (slice 7, §Phase 5)` list remains to be run.
- **Release (reobfuscated) jar Prism test** — `PORT_PLAN.md`, `## Slice 7 — Polish`, acceptance: jar copied to deploy dir "and verified (hash) in real Prism 1.8.9 …"; not done per `PORTING_LOG.md`.
- **Docs deferred** — `PORT_PLAN.md`, `## Slice 7` names `ARCHITECTURE`, `FEATURES`, `RENDERING`, `DEPENDENCIES`, `CHANGELOG`, `PORTING_NOTES`; none exist in the tree.

---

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

## H. Unresolved Technical Questions / Assumptions / Risks

**Unresolved / outstanding verifications (not yet done):**

- Transfer **slot indices in-game** — `API_DELTA.md`, `## D. Remaining slice-time verifications`: "Container slot indices for transfer (verified in-game per TEST_MATRIX)"; `PORTING_LOG.md` flags MP transfer/cheat as UNVERIFIED.
- `GuiConfig 7/8-arg overloads (unused)`; `Item.getCreativeTabs()` call-site shape; `getSubBlocks` error paths; `GlStateManager` members (compile-verified) — `API_DELTA.md`, `## D`.
- Bundled-lib versions (Guava/commons-lang3/authlib/netty) — `API_DELTA.md`, `## D`: "at first slice-1 compile" (build succeeded, but the doc never records the resolved versions).
- `VersionChecker` IMC behavior on 1.8.9 — `ASSUMPTIONS.md` item 8: "If absent on 1.8.9 Forge, IMC is a no-op/harmless; P2 priority, silent degrade." (silent-degrade, unresolved in principle).
- No **observed 1.10.2 behavioral baseline** exists (no 1.10.2 runtime) — `ASSUMPTIONS.md` item 3.

**Top 5 risks (as documented):**

1. **F15 brewing reimplementation** — `FEATURE_LEDGER.md`, `## Top 5 risks`: "brewing reimplementation (1.9+ potion system has no equivalent)."
2. **F07 batched RenderItem fast path + AT'd renderModel** — same heading.
3. **F20/F09 access transformer re-derivation** — same heading.
4. **F03 fluid-capability subtype check** — same heading.
5. **F13 tipped-arrow FEATURE-LOSS** — same heading.

**Assumptions (full set):** `JEI\PORTING\ASSUMPTIONS.md` items 1–11 (source completeness, permission, no runtime baseline, display available, SAVE COMPAT N/A, mod-ID case, stable_22 target, VersionChecker best-effort, Gradle/FG, no new dependencies, build recipe). See §O.

---

## I. Architecture Decisions

| Decision | Rationale / quote | Citation |
|---|---|---|
| Full source tree copied, architecture preserved; adapt per-API_DELTA rather than restructure | "full source tree copied (architecture preserved), then per-API_DELTA adaptations… No refactors, no rebalance." | `PORTING_LOG.md`, `# PORTING_LOG.md — batch S1–S6 (2026-10-09)`. |
| Backport (not forward port): CLASS B | "**B — backport** (confirmed Phase 1)." | `STATE.md`, `## Mission parameters`, `CLASS`. |
| Unified event bus — no registration changes | "FMLCommonHandler in 1.8.9 sets `eventBus = MinecraftForge.EVENT_BUS` … **FML bus and Forge bus are the same object**. Every JEI handler stays registered on `MinecraftForge.EVENT_BUS` exactly as in source; no bus changes." | `API_DELTA.md`, `## C. Event buses`. |
| AT used for private `renderModel` + fields | "RenderItem.renderModel… are **private** in 1.8.9 … the AT is load-bearing, not cosmetic." | `API_DELTA.md`, `## B`. |
| Capability → legacy substitutions (fluids) | "SubtypeRegistry fluid branch → legacy: `item instanceof IFluidContainerItem → getFluid()` plus `FluidContainerRegistry.getFluidForFilledItem(stack)`" | `API_DELTA.md`, A13. |
| Brewing reimplemented on metadata potions, vanilla-only | "reimplement on 1.8.9 metadata potions (`PotionHelper`, damage values)" | `FEATURE_LEDGER.md`, F15. |
| Keep channel name `"JEI"`, mod ID uppercase | "Preserved exactly; 1.8.9 accepts uppercase IDs" | `ASSUMPTIONS.md`, item 6. |
| Offline builds, shared `~/.gradle` cache | "Builds always offline (shared `~/.gradle` cache)" | `PORT_PLAN.md`, header. |
| No new dependencies | "No new dependencies… Port adds no libraries, telemetry, or network calls" | `ASSUMPTIONS.md`, item 10. |
| Slice order for a registry-free mod | "JEI registers no blocks/items/worldgen, so the default slice order collapses to: scaffold → foundation → data → overlay → recipes → sync → polish." | `PORT_PLAN.md`, header. |
| `@Mod` version + Forge dep ranges | `acceptedMinecraftVersions = "[1.8.9]"`, `dependencies = "required-after:Forge@[11.15.1.2318,);"` | `JEI\JEI-1.8.9\src\main\java\mezz\jei\JustEnoughItems.java` (source, not prose doc) — consistent with `PORTING_LOG.md`, S1. |

---

## J. Testing Procedures and Results

### J.1 Documented procedures

- Per-slice loop: "read source → API_DELTA lookup → write 1.8.9 code → `gradlew build --offline` → runClient (+runServer where relevant) → slice acceptance test → update ledger + STATE → commit…" — `PORT_PLAN.md`, header.
- TEST_MATRIX protocol: "Status values: untested | passed | failed | UNVERIFIED-CLIENT. Client rows stay UNVERIFIED-CLIENT until a headed-client test passes. MP = dedicated runServer + headed client. SP = single-player." — `TEST_MATRIX.md`, header.
- Global gates: "clean `build --offline` from clean checkout; dedicated-server boot with no client-class errors; save/reload…; full log audit clean; asset linter run; **release reobfuscated jar in real Prism 1.8.9** (dev success ≠ proof); full matrix re-run after each merged slice (regression)." — `TEST_MATRIX.md`, `Global gates (slice 7, §Phase 5)`.

### J.2 Documented results (claims)

- "`compileJava --offline`: 99 errors → 0. Full `build --offline` GREEN, reobf `jei_1.8.9-3.14.8.jar` (467 KB)." — `PORTING_LOG.md`, `## Tests`. Evidence: `compile1.log` (99 errors) … `compile5.log` (SUCCESS), `build1.log`, `build2.log`.
- "Dedicated server: JEI loads, full lifecycle (Stopping/Stopped delivered), no client-class errors; only standard dev-banner FML ERRORs + hidden-window log4j/AWT noise (same as Phase 0 baseline)." — `PORTING_LOG.md`, `## Tests`. Corroborated by `run\logs\fml-server-latest.log`.
- "Client: user-tested, works fine (per user 2026-10-09; no further client probing per instruction)." — `PORTING_LOG.md`, `## Tests`. Log-level corroboration: `run\logs\latest.log` reaches `Finished Starting JEI`.
- "Failures during work: 2 bad edits (GuiEventHandler mouse-body deletion; VanillaPlugin import removal), both caught immediately and repaired; FakeClientPlayer override wrongly dropped then restored…; 4-iteration IChunkProvider stub completion…" — `PORTING_LOG.md`, `## Tests`.

### J.3 Results not evidenced by any log

| Claim | Evidence status |
|---|---|
| "client user-tested OK" / feature-level behavior | No log records clicks, search, recipes, transfer, or cheat. `runClient1.log`/`latest.log` stop at startup + world join. |
| "dedicated server loads JEI cleanly" | Corroborated only for lifecycle/load; `runServer1.log` itself is truncated (log4j errors + BUILD SUCCESSFUL). Full evidence is in `run\logs\fml-server-latest.log`. |
| MP transfer / cheat / handshake | `PORTING_LOG.md` explicitly says "UNVERIFIED". |
| Release-jar Prism test | Not done; not evidenced. |
| TEST_MATRIX rows | All `untested`; no `passed` rows exist. |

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

## L. Duplicate Information

| Fact | Locations (all cited) |
|---|---|
| Source/target/version/loader/license | `STATE.md`, `## Mission parameters`; `ASSUMPTIONS.md`, item 1; `PORTING_LOG.md`, header; `FEATURE_LEDGER.md`, header; `API_DELTA.md`, intro. |
| "242 `.java` files" | `ASSUMPTIONS.md`, item 1; `FEATURE_LEDGER.md`, `# FEATURE_LEDGER.md` + `## Gate check`; `PORTING_LOG.md`, `## What was done` (S1: "All 242 files"). |
| 25 missing types / 151 present | `API_DELTA.md`, intro + `## A`; `STATE.md`, `## Gates passed` Phase 2; `types-check.txt`. |
| A01–A25 resolutions | `API_DELTA.md`, `## A`; re-summarized in `FEATURE_LEDGER.md` row notes (F03/F07/F08/F13/F15/F16/F17/F18/F19) and `PORTING_LOG.md`, `## What was done` (S1–S6). |
| Slice responsibilities | `PORT_PLAN.md`, `## Slice 1`–`## Slice 7`; restated in `FEATURE_LEDGER.md` `## Rows` (Slice column) and `TEST_MATRIX.md` table. |
| Behavioral deviations | `PORTING_LOG.md`, `## Behavioral deviations` (10 items); each also in `API_DELTA.md` (A07–A25) and/or `FEATURE_LEDGER.md` notes. |
| Top-5 risks | `FEATURE_LEDGER.md`, `## Top 5 risks`; echoed in `PORTING_LOG.md` slice risk fields (`PORT_PLAN.md` "Risk: H/M/L"). |
| "Slice 7 excluded" | `PORTING_LOG.md`, `## Remaining / not done`; `STATE.md`, `## Current phase` + `## Next action`. |
| "No observed behavioral reference" | `ASSUMPTIONS.md`, item 3; `STATE.md`, `## Notes / deviations from earlier assumptions`. |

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

## P. Contradictory Statements (both quotes + paths/headings; NOT resolved)

1. **Brewing `getRecipes()` existence in 1.8.9.**
   - "`PotionType/PotionUtils/PotionTypes` are 1.9+ → reimplement on 1.8.9 metadata potions (`PotionHelper`, damage values); `BrewingRecipeRegistry` verify in 2318. Phase 2: **NO `getRecipes()`**/`doReaction`/`isReagent` in 1.8.9 → vanilla-only brewing tab (modded recipes not enumerable, partial FEATURE-LOSS)…" — `JEI\PORTING\FEATURE_LEDGER.md`, row F15 notes.
   - "brewing reimplemented on metadata potions (getOutput BFS + **getRecipes() modded triples — 1.8.9 registry HAS getRecipes, contrary to Phase 2 grep**)." — `JEI\PORTING\PORTING_LOG.md`, `## What was done (per slice)`, S5.
   - (Also `STATE.md`, `## Gates passed`, Phase 2: "no `getRecipes()`/`doReaction`/`isReagent` (brewing = vanilla-only)" — same contradiction.)

2. **Javac warnings.**
   - "reobf `jei_1.8.9-3.14.8.jar`, 467 KB, **zero javac warnings**" — `JEI\PORTING\STATE.md`, `## Current phase`.
   - "Warnings: **only standard FG banner + deprecation/unchecked notes** (same class as any FG build)." — `JEI\PORTING\PORTING_LOG.md`, `## Tests`.
   - Compile logs show e.g. `Note: Some input files use or override a deprecated API.` / `Note: Some input files use unchecked or unsafe operations.` — `compile5.log`, `runClient1.log`.

3. **Test status of implemented features.**
   - Every row: "| F02 startup wiring/restart | S3 | client | … | **untested** |" (and all other rows) — `JEI\PORTING\TEST_MATRIX.md`, table.
   - "client user-tested OK. Ledger rows flipped to implemented." — `JEI\PORTING\STATE.md`, `## Current phase`; and every ledger status "implemented (batch S1-S6 2026-10-09, uncommitted, **client-verified by user**)" — `JEI\PORTING\FEATURE_LEDGER.md`, `## Rows`.

4. **Access-transformer entry count.**
   - "AT re-derived (4 entries verbatim, **2** RenderItem entries repathed…)" and F20 "AT (6 entries)" and `STATE.md` "AT (6 entries) | S1". — `JEI\PORTING\STATE.md`, `## Gates passed` Phase 2; `JEI\PORTING\FEATURE_LEDGER.md`, F20; `JEI\PORTING\TEST_MATRIX.md`, row "F20 AT (6 entries)".
   - Actual file contains **7 transform rules** (4 `GuiContainer` + 1 `GuiTextField` + 2 `RenderItem`) — `JEI\JEI-1.8.9\src\main\resources\jei_at.cfg`; runtime log says "**Loaded 7 rules** from AccessTransformer mod jar file … jei_at.cfg" — `JEI\JEI-1.8.9\run\logs\fml-server-latest.log`.

5. **Observed behavioral reference.**
   - "there is currently **NO observed behavioral reference** — source is the sole authority." — `JEI\PORTING\ASSUMPTIONS.md`, item 3.
   - "Client: **user-tested, works fine** (per user 2026-10-09…)" — `JEI\PORTING\PORTING_LOG.md`, `## Tests`; "client user-tested OK." — `JEI\PORTING\STATE.md`, `## Current phase`.

6. **"100% implemented" vs "Slice 7 excluded / MP unverified".**
   - "Slices 1–6 implement **100% of rows** marked port/adapt/reimplement/drop (F00–F20); slice 7 verifies all." — `JEI\PORTING\PORT_PLAN.md`, `## Coverage statement (Phase 3 gate)`.
   - "- Slice 7 (excluded by instruction)… MP transfer/cheat paths UNVERIFIED…" — `JEI\PORTING\PORTING_LOG.md`, `## Remaining / not done`.

7. **Deploy path / run mods vs release test.**
   - "deploy dir for release-jar tests: `…\PrismLauncher\instances\1.8.9\minecraft\mods`." — `JEI\PORTING\PORT_PLAN.md`, header.
   - "release-jar Prism test" listed as **not done** — `JEI\PORTING\PORTING_LOG.md`, `## Remaining / not done`. `JEI\JEI-1.8.9\run\mods` is empty (filesystem check); no jar was deployed into `run/mods`.

---

## Q. Outdated / Deprecated Docs

| Doc + heading | Why outdated | Supporting citation |
|---|---|---|
| `JEI\PORTING\TEST_MATRIX.md`, whole table | Statuses all `untested`, but implementation status was later flipped to "implemented … client-verified". Matrix predates `feat-flip-status.ps1`. | `TEST_MATRIX.md` rows vs `FEATURE_LEDGER.md`, `## Rows`; `evidence\flip-status.ps1`. |
| `JEI\PORTING\PORT_PLAN.md`, `## Slice 1`–`## Slice 7` | Written in future tense ("will", "Acceptance:"); S1–S6 already executed per `PORTING_LOG.md`. | `PORT_PLAN.md` vs `PORTING_LOG.md`, `# PORTING_LOG.md — batch S1–S6`. |
| `JEI\PORTING\API_DELTA.md`, `## D. Remaining slice-time verifications` | Several items since resolved: `FurnaceRecipes.getSmeltingList` "compiled OK — actually verified by green build"; `HoverChecker/GuiUtils members (compile-verified)`. | `API_DELTA.md`, `## D` vs `PORTING_LOG.md`, `## Remaining / not done`. |
| `JEI\PORTING\FEATURE_LEDGER.md`, F15 note "NO getRecipes()" | Superseded by later finding "1.8.9 registry HAS getRecipes". | `FEATURE_LEDGER.md`, F15 vs `PORTING_LOG.md`, S5. |
| `JEI\PORTING\FEATURE_LEDGER.md`, F03/F07/F14/F16 "verify" notes | Many `verify` notes now resolved by green build / later slices but not edited (e.g., F14 `FurnaceRecipes` names, F07 `renderModel` private, F16 `creativeTabArray`). | `FEATURE_LEDGER.md`, `## Rows` vs `PORTING_LOG.md`, `## What was done`. |
| `JEI\PORTING\ASSUMPTIONS.md`, item 3 | Superseded by `STATE.md` note that the item was updated ("ASSUMPTIONS.md #3 updated"). | `STATE.md`, `## Notes / deviations from earlier assumptions`. |
| `JEI\JustEnoughItems-1.10\README.md` | Upstream 1.10.2 readme; references a 1.10-era CurseForge project and Jenkins badge; not the port. | `README.md`, `# [JustEnoughItems (JEI)]`. |
| `JEI\JustEnoughItems-1.10\.github\ISSUE_TEMPLATE.md` | Upstream-only; not updated for the port. | N/A (file scope). |
| `JEI\PORTING\evidence\runClient.log` / `runServer.log` | Phase 0 **scaffold** logs, not the port; easily mistaken for final evidence. | `runClient.log`/`runServer.log` line: `JEI 1.8.9 scaffold alive: toolchain proof only.` |
| `JEI\JEI-1.8.9\src\main\resources\mcmod.info` | Contains unresolved placeholders `${version}` / `${mcversion}`. | Filesystem read of `mcmod.info`. |
| `JEI\JEI-1.8.9\run\logs\*` (gzip + latest) | Runtime artifacts; `fml-client-latest.log` is from the Phase 0 scaffold (15:54), while `latest.log`/`fml-server-latest.log` are post-port — mixed vintages in one directory. | File timestamps (09/10/2026 15:54 vs 19:19). |

---

## Summary of Most Material Findings

- Documentation set is internally rich (7 PORTING `.md` + 3 evidence `.txt` + 9 scripts/logs) but **no row in `TEST_MATRIX.md` has ever been marked passed**; runtime evidence is limited to startup/build/server-lifecycle logs.
- The three highest-impact documentation defects for downstream consumers are: (§P2) "zero javac warnings" vs "deprecation/unchecked notes"; (§P1) `getRecipes()` present v. absent; (§P3) "untested" v. "client-verified".
- JEI-1.8.9 itself ships **no prose docs**, and its `mcmod.info` retains unresolved `${version}`/`${mcversion}` placeholders.
- The port is **uncommitted**, **no git repo exists**, and **Slice 7 (release-jar Prism test, log audit, asset linter, final docs) is entirely outstanding** (`STATE.md` `## Current phase`/`## Next action`; `PORTING_LOG.md` `## Remaining / not done`).
