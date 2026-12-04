# Documentation Audit — Actually Additions 1.8.9 Port

Read-only audit. No existing file was modified, moved, renamed, or deleted. Paths are relative to `minecraft mods\` unless stated otherwise. "NOT STATED" means the item was absent from the reviewed documentation. Contradictions are quoted, not resolved.

Scope reviewed: `actually additions\ActuallyAdditions-1.11.2\`, `actually additions\ActuallyAdditions-1.8.9\`, and `actually additions\PORTING\`.

---

## A. Document Inventory Table

| Path (relative to "minecraft mods") | Purpose / type | Size (bytes) | Notes |
|---|---|---|---|
| `actually additions\ActuallyAdditions-1.11.2\README.md` | Upstream README | 838 | CurseForge/Jenkins/ModMaven links; no version stated in file. |
| `actually additions\ActuallyAdditions-1.11.2\update\changelog.md` | Upstream changelog, `# 1.11.2-r110` back to `# 1.7.10-r1` | 62,344 | 1143 lines; source for "1.11.2 r110" claim. |
| `actually additions\ActuallyAdditions-1.8.9\README.md` | Fork README | 257 | Points to Minecraft Forum thread; no version. |
| `actually additions\ActuallyAdditions-1.8.9\update\changelog.md` | Fork changelog, `# 1.8.9-r26` back to `# 1.7.10-r1` | 15,303 | 306 lines; records the original `# 1.8.9-r22` "1.8.9 PORT!". |
| `actually additions\ActuallyAdditions-1.8.9\update\updateVersion.txt` | Prose .txt; update-checker fallback string | 103 | Content `1.7.10-r21`; explicitly "Don't change." |
| `actually additions\PORTING\PORTING_STATUS.md` | Status snapshot / milestone table | 1,249 | Dated by content to M0 baseline era. |
| `actually additions\PORTING\FINAL_REPORT.md` | Report / evidence index | 1,681 | Cites a log that does not exist (see P). |
| `actually additions\PORTING\STATE.md` | Session state / gate log | 2,934 | "Updated: 2026-11-29 · session 1". |
| `actually additions\PORTING\SLICE.md` | Current-slice pointer | 107 | Names M1-slice-1 r28. |
| `actually additions\PORTING\PORT_PLAN.md` | Milestone plan M0–M9 | 6,541 | Acceptance tests per milestone. |
| `actually additions\PORTING\PORTING_LOG.md` | Chronological deviation/fix log | 10,904 | 175 rendered lines; newest entry SLICE 2b (r31). |
| `actually additions\PORTING\ARCHITECTURE.md` | Architecture / adaptation decisions | 2,960 | Layers, forced 1.8.9 adaptations, invariants. |
| `actually additions\PORTING\API_DELTA.md` | API mapping 1.11.2→1.8.9 | 12,708 | Per-symbol, V/I/NO EQUIV legend. |
| `actually additions\PORTING\ASSUMPTIONS.md` | Mission-parameter assumptions | 5,678 | Includes a "REVOKED" naming decision. |
| `actually additions\PORTING\DEPENDENCIES.md` | Dependency matrix | 2,999 | 1.11.2 use vs 1.8.9 availability. |
| `actually additions\PORTING\FEATURES.md` | Human-readable parity roll-up | 3,506 | Defers authority to FEATURE_LEDGER. |
| `actually additions\PORTING\FEATURE_LEDGER.md` | Authoritative per-row feature ledger | 17,617 | Rows A1–H26, all statuses mostly `todo`. |
| `actually additions\PORTING\RENDERING.md` | Rendering rules and strategy | 2,957 | Contains open questions. |
| `actually additions\PORTING\TEST_MATRIX.md` | Verification matrix M0–M9 | 5,061 | Defines AUTO / MANUAL-CLIENT / OBSERVED. |
| `actually additions\PORTING\evidence\artifact-hash.txt` | Evidence; sha256 of a jar | 66 | Hash only. |
| `actually additions\PORTING\evidence\artifact-last.txt` | Evidence; last artifact record | 249 | Points to `ActuallyAdditions-1.8.9-r31.jar`, size 1954624, 1025 assets. |
| `actually additions\PORTING\evidence\asset-lint-baseline.txt` | Evidence; lint summary (UTF-16) | 310 | "0 error(s), 0 warning(s)", 93 orphan textures. |
| `actually additions\PORTING\evidence\jar-hash-baseline.txt` | Evidence; baseline sha256 (UTF-16) | 148 | Hash `CAA85F…7B0`. |
| `actually additions\PORTING\evidence\build-2318-baseline.log` | Evidence; build log (UTF-16) | 4,468 | Ends `BUILD SUCCESSFUL`. |
| `actually additions\PORTING\evidence\build-last.log` | Evidence; latest build log | 4,478 | Ends `BUILD SUCCESSFUL`, 43.521 secs. |
| `actually additions\PORTING\evidence\reobf-javap-sample.txt` | Evidence; javap reobf sample | 4,907 | TileEntityBase/BlockBase/Util/PacketHandler/ActuallyAdditions. |
| `actually additions\PORTING\evidence\reobf-javap-last.txt` | Evidence; javap reobf last | 7,062 | Adds `InitBlocks` symbol list. |
| `actually additions\PORTING\evidence\smoke-server-result.txt` | Evidence; server smoke result | 728 | Jar `1.8.9-r27`, server ready True, 0 errors. |

**Excluded / noise (not documentation):** `ActuallyAdditions-1.11.2\LICENSE.md`, `ActuallyAdditions-1.8.9\LICENSE.md` (licenses); `PORTING\.smoke\probe\eula.txt`, `PORTING\.smoke\server\eula.txt` (eula.txt); `PORTING\tools\*.py`, `PORTING\tools\*.ps1` (scripts, not md/txt); `.smoke\**\*.json`, `*.cfg`, `*.log`, `*.dat`, `*.mca` and `*.jar` under `.smoke` (runtime artifacts). No "texture placeholder .txt" files were present; no documented `.java`/`.gradle` files are enumerated here because only docs were in scope.

---

## B. Mod Facts

| Fact | Value | Evidence (path → heading) |
|---|---|---|
| Mod name | Actually Additions | `PORTING\ASSUMPTIONS.md` → `## Mission parameters` row "MOD_NAME / MOD_ID" = "Actually Additions / `actuallyadditions` (Sponge name: `ActuallyAdditions`)" |
| Original / upstream MC version | 1.11.2 | `PORTING\FEATURE_LEDGER.md` → line 3 "Reference = `ActuallyAdditions-1.11.2` (r110). Working tree = `ActuallyAdditions-1.8.9` (r26)."; `ActuallyAdditions-1.11.2\update\changelog.md` → `# 1.11.2-r110` |
| Upstream source version | 1.11.2 **r110** | `PORTING\ASSUMPTIONS.md` → `## Mission parameters` "SOURCE_VERSION (A) — **behavioural authority** | **1.11.2 (r110)**"; `PORTING\FEATURE_LEDGER.md` line 3 |
| Fork base | `ActuallyAdditions-1.8.9` (r26, historically ported from 1.7.10) | `PORTING\ASSUMPTIONS.md` → `## Mission parameters` row "FORK BASE"; `ActuallyAdditions-1.8.9\update\changelog.md` → `# 1.8.9-r26` |
| Target MC version | MC 1.8.9, Forge 11.15.1.2318, MCP stable_22, JDK 8, ForgeGradle 2.1, Gradle 2.7 | `PORTING\ASSUMPTIONS.md` → `## Mission parameters` row "TARGET" |
| Current doc version | `1.8.9-r31` (artifact) / `1.8.9-r28` (STATE/SLICE) | `PORTING\evidence\artifact-last.txt` line 1 `…ActuallyAdditions-1.8.9-r31.jar`; `PORTING\STATE.md` → `## Current position` "version `1.8.9-r28`" |

### PORT STATUS — exact quotes

- `PORTING\PORTING_STATUS.md` → `# PORTING STATUS` (line 5): "| M0 Baseline (2318, build, reobf, jar) | **DONE — awaiting user client test** | jar deployed to Prism `mods` |"
- `PORTING\PORTING_STATUS.md` → line 6: "| M1 Registry + assets modernization | not started | plan agreed in `PORT_PLAN.md` |" (M2–M9 likewise "not started").
- `PORTING\FINAL_REPORT.md` → line 3: "Status: **in progress** — Phase 0 complete, milestones M1–M9 pending."
- `PORTING\STATE.md` → `## Current position` line 9: "| Phase | 0 **passed** · 1 **passed** · 2 **passed** · 3 **passed** · 4 (implementation) not started |"
- `PORTING\STATE.md` → line 11: "| Next action | user client test of r28: open Double Furnace / Double Crusher, press the `S` button, verify split + relog persistence |"
- `PORTING\SLICE.md` → line 2: "M1-slice-1 (auto-split button, r28): implemented, built, deployed — awaiting client test."
- `PORTING\PORTING_STATUS.md` → `## Verified so far`: "build green on Forge 2318 / stable_22 / JDK 8, offline." / "reobfuscated jar boots a real 1.8.9 dedicated server; mod initialises; no client classes."

---

## C. Implemented Subsystems

Per `PORTING\PORTING_LOG.md` headings (all entries state build/jar-verify/deploy but explicitly defer client verification):

- **M0 toolchain + baseline** (`## M0 — toolchain + baseline (2026-11-29)`): build on Forge `1.8.9-11.15.1.2318-1.8.9`, `stable_22`, https repos, `runDir="run"`, version `1.8.9-r27`; evidence listed.
- **M0 asset baseline audit** (`## M0 — asset baseline audit`): `tools/asset-lint.py` "0 errors, 93 orphan textures".
- **M0 dedicated-server smoke test** (`## M0 — dedicated-server smoke test`): "The reobfuscated jar loads: `ActuallyAdditions` initialises, 70/71 blockstates and all 308 item models resolve, no `net.minecraft.client.*` access, zero server-thread errors."
- **SLICE 1 — auto-split button, Double Furnace / Double Crusher (r28)** (`## SLICE 1 …`): behaviour ported and files listed.
- **SLICE 1b — unlocalized tooltip fix (r29)** (`## SLICE 1b …`).
- **SLICE 2 — laser relay model/texture/beam, storage crate model/texture (r30)** (`## SLICE 2 …`).
- **SLICE 2b — crate edge gaps, beam culling, crate break particles (r31)** (`## SLICE 2b …`).

The higher-level systems listed in `PORTING\ARCHITECTURE.md` → `## Layers` (api, mod, blocks, items, tile, inventory, network, booklet, gen, event, config, jei, util) are described as "to be reproduced on 1.8.9" — i.e. target structure, not a statement of implementation.

---

## D. Completed Milestones

- **M0 — Baseline checkpoint**: `PORTING\PORT_PLAN.md` → `## M0 — Baseline checkpoint (DONE)`, with evidence `evidence/build-2318-baseline.log`, `evidence/reobf-javap-sample.txt`, `evidence/jar-hash-baseline.txt`.
- `PORTING\PORTING_STATUS.md` line 5 marks M0 "**DONE — awaiting user client test**".
- `PORTING\STATE.md` → `## Gate log` marks gates `0a Legal`, `0b Toolchain`, `0d Baseline`, `1 Inventory`, `2 API delta`, `3 Plan` as `**PASS**`; `0c Display` "**N/A by instruction**".
- Server-boot evidence: `PORTING\evidence\smoke-server-result.txt` "server ready : True", "server ERROR : 0", "client-class : 0".

No other milestone is documented as complete.

---

## E. Remaining / Incomplete Milestones

From `PORTING\PORT_PLAN.md` and `PORTING\PORTING_STATUS.md` (M1–M9):

- **M1** Curated backports / "Registry + assets modernization" — `PORT_PLAN.md` → `## M1 — Curated backports…`; status "not started" (`PORTING_STATUS.md` line 6) but a slice named "M1-slice-1" is in progress (`SLICE.md`; `STATE.md`).
- **M2** Core infrastructure parity — `PORT_PLAN.md` → `## M2 — Core infrastructure parity`.
- **M3** Tools and items parity — `PORT_PLAN.md` → `## M3 …`.
- **M4** Machine parity part 1 — `PORT_PLAN.md` → `## M4 …`.
- **M5** Laser network + item logistics — `PORT_PLAN.md` → `## M5 …`.
- **M6** Farmer — `PORT_PLAN.md` → `## M6 …`.
- **M7** World: worm, lush caves, villages — `PORT_PLAN.md` → `## M7 …`.
- **M8** Booklet, JEI, trials — `PORT_PLAN.md` → `## M8 …`.
- **M9** Polish, docs, release verification — `PORT_PLAN.md` → `## M9 …`.

`PORTING\FEATURES.md` → parity table marks essentially every row "pending" (e.g. "pending (M2/M4 rename + infra)", "pending (M3 filter, M5 relay)"). `PORTING\FEATURE_LEDGER.md` → sections A–H carry mostly `todo` statuses.

---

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

## H. Unresolved Technical Questions / Assumptions / Risks

- `PORTING\RENDERING.md` → `## Open questions to verify when the first TESR lands`: "`TileEntityRendererDispatcher` static-renderer fields vs instance registration in 2318." and "Whether `EnumWorldBlockLayer.CUTOUT` must be returned for the laser relay/empowerer shells." Stated as "resolved against `%TEMP%\aa\mcsrc` before writing code".
- `PORTING\FEATURE_LEDGER.md` → `## Risks (top 5)`: B4 blockstate multipart→variants; D1/D8 capability + NBT sync rewrite; H1–H4 laser network; B1 registry rename; F7 farmer behaviour API + H6 booklet reimplement.
- `PORTING\STATE.md` → `## Pending user decisions`: (1) "**Curation list** (blocking M1)"; (2) r26 save compat declared "now a non-issue".
- `PORTING\PORTING_STATUS.md` → `## Blocked`: "Nothing hard. Three product decisions are pending (see `STATE.md`)." (state lists two — see P).
- `PORTING\ASSUMPTIONS.md` → mission parameters not supplied in brief (MOD_NAME/ID, MOD_VERSION, SOURCE_VERSION, FORK BASE, TARGET, LICENSE, SCOPE, SIDES, DEPENDENCIES, SAVE COMPAT, PRIORITIES, ENVIRONMENT).
- Open divergence risk stated in `PORTING\PORT_PLAN.md` → `## Ordering rationale` item 5: "Booklet last: it documents features, so it must not be written against a moving target."
- `PORTING\ASSUMPTIONS.md` → `## Naming decision (REVOKED — user curates)` states a blanket rename is "not a curated change" and "**Existing r26 content keeps its current names** … No mass rename" — directly at odds with ledger rows B1/B2/F2/G2 (see P).

---

## I. Architecture Decisions

`PORTING\ARCHITECTURE.md` → `## Adaptation decisions (forced by 1.8.9)`:
1. **Block states**: keep `PropertyInteger meta` scheme; encode 1.11.2 multi-property states into meta.
2. **Energy**: `net.minecraftforge.energy` absent; use vendored `cofh.api.energy.IEnergyStorage`; "`CustomEnergyStorage` … re-applies saved energy *after* level restoration (guard against the classic clamp-on-load bug)."
3. **Sync**: `getUpdateTag/handleUpdateTag` absent; keep `getDescriptionPacket` → `S35PacketUpdateTileEntity`; expose 1.11.2 `NBTType` enum on top.
4. **Networking**: port generic `PacketServerToClient`/`PacketClientToServer` + `IDataHandler` 1:1; delete per-purpose packets.
5. **Text**: `IChatComponent`/`ChatComponentText`/`EnumChatFormatting`/`StatCollector`.
6. **Items**: no `EnumHand`; no `ItemStack.EMPTY`; use `StackUtil.isStackEmpty`; `ItemStackHandler`+`SlotItemHandler` unchanged.
7. No Forge `RegistryEvent`, `SoundEvent`, `NonNullList`, `DataParameter`.

`PORTING\ARCHITECTURE.md` → `## Invariants that must not drift`: mod id `actuallyadditions`, `ActuallyAdditionsAPI.MOD_ID`, logger name; NBT keys of every TE; GuiHandler ids and slot geometry; public API names; attribution/licence headers.

Process/architecture decisions:
- One milestone = one deployable verified artifact; no milestone starts before the previous is accepted (`PORT_PLAN.md` → line 3).
- M2–M8 are "**menus**, not an automatic sequence" (`PORT_PLAN.md` → `## M2..M8 — are now **menus**…`).
- Curation rule: "Work is driven by the user's list, not by the delta table." (`ASSUMPTIONS.md` → `## Curation rule`).

---

## J. Testing Procedures and Results

Procedures — `PORTING\TEST_MATRIX.md`:
- Verification kinds: "**AUTO** — `PORTING/tools/*`", "**MANUAL-CLIENT** — the user performs it in Prism `1.8.9(1)`", "**OBSERVED** — I read `fml-client-latest.log`".
- Rule (line 7): "A client row is only ever marked `VERIFIED-CLIENT` after a user report. `AUTO` never implies it."
- Per-milestone rows M0–M9 with Pass conditions (e.g. M0 row A1 "launch Prism `1.8.9(1)` with only the AA jar in `mods`"; M2 `smoke-server.ps1` "server reaches "Done", 0 exceptions, 0 `net.minecraft.client` loads").

Results / evidence:
- `build-2318-baseline.log` tail: "BUILD SUCCESSFUL" (24.008 secs).
- `build-last.log` tail: "BUILD SUCCESSFUL" (43.521 secs).
- `asset-lint-baseline.txt`: "blockstates: 71   item models: 308   model files: 495" / "== 0 error(s), 0 warning(s) ==".
- `reobf-javap-sample.txt`: dev names present for TileEntityBase/BlockBase/Util/PacketHandler/ActuallyAdditions; `reobf-javap-last.txt` additionally lists `InitBlocks`.
- `smoke-server-result.txt`: "jar … ActuallyAdditions-1.8.9-r27.jar", "server ready : True", "exit code : 0", "blocks sent : 70 (acknowledged 11)", "items sent : 308 (acknowledged 181)", "server ERROR : 0", "client-class : 0", "suspect lines: 1" (a "Can't keep up!" warning).
- `artifact-last.txt`: r31 jar, size 1954624, sha256 `91725945…27091`, assets 1025.

Note: the only recorded smoke-server run targets `r27`; no smoke result was found for r28–r31.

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

## L. Duplicate Information

- **r26 name typos** (`itemCrystalLightBLue`, `itemPotionRIng`): `PORTING_STATUS.md` → `## Known defects at baseline`; `FINAL_REPORT.md` → `## Known issues`; `PORTING_LOG.md` → `## M0 — asset baseline audit` table.
- **93 orphan textures**: `PORTING_STATUS.md` → `## Known defects at baseline`; `FINAL_REPORT.md` → `## Known issues`; `PORTING_LOG.md` → `## M0 — asset baseline audit`; `evidence\asset-lint-baseline.txt`.
- **Toolchain facts** (Forge 2318, stable_22, JDK 8, offline): `ASSUMPTIONS.md` → `## Toolchain facts (verified, not assumed)`; `STATE.md` → `## Gate log` row 0b; `FINAL_REPORT.md` → `## Outcome (so far)`.
- **Build/run commands**: `FINAL_REPORT.md` → `## Build / run instructions` and `STATE.md` → `## Environment reminders` repeat the same `cd …; $env:JAVA_HOME=…; .\gradlew.bat build --offline`.
- **M0 status**: `PORTING_STATUS.md` table, `PORT_PLAN.md` → `## M0 — Baseline checkpoint (DONE)`, `FINAL_REPORT.md` line 3, `STATE.md` → `## Gate log`.
- **Energy substitution** (CoFH instead of Forge Energy): `ARCHITECTURE.md` → item 2; `DEPENDENCIES.md`; `ASSUMPTIONS.md` → `## Cross-version API facts`; `API_DELTA.md` → `## 5. Energy / capabilities`.
- **Sync path** (`S35PacketUpdateTileEntity` instead of `getUpdateTag`): `ARCHITECTURE.md` → item 3; `API_DELTA.md` → `## 4. Tile entities`; `PORT_PLAN.md` → `## M2` key decisions.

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

## P. Contradictory Statements

1. **M1 status: "not started" vs an in-progress M1 slice.**
   - `PORTING\PORTING_STATUS.md` line 6: "| M1 Registry + assets modernization | not started | plan agreed in `PORT_PLAN.md` |"
   - `PORTING\SLICE.md` line 2: "M1-slice-1 (auto-split button, r28): implemented, built, deployed — awaiting client test."
   - `PORTING\STATE.md` → `## Current position`: "Current milestone | M1 slice 1 — auto-split button … version `1.8.9-r28`".
   - `PORTING\PORTING_LOG.md` → `## SLICE 1`, `## SLICE 1b`, `## SLICE 2`, `## SLICE 2b`.

2. **Phase progress wording.**
   - `PORTING\FINAL_REPORT.md` line 3: "Status: **in progress** — Phase 0 complete, milestones M1–M9 pending."
   - `PORTING\STATE.md` line 9: "Phase | 0 **passed** · 1 **passed** · 2 **passed** · 3 **passed** · 4 (implementation) not started".

3. **M0 completion wording.**
   - `PORTING\PORTING_STATUS.md` line 5: "**DONE — awaiting user client test**".
   - `PORTING\FINAL_REPORT.md` → `## Known issues` and `STATE.md` → gate 0c treat M0 client rows as unverified; `PORTING\PORTING_STATUS.md` → `## Verified so far` also lists server boot. (Both "done" and "awaiting test" appear in the same table row.)

4. **Evidence file referenced but absent.**
   - `PORTING\FINAL_REPORT.md` → `## Evidence index` row "server boot": "`evidence/smoke-server-last.log`, `evidence/smoke-server-result.txt`".
   - Evidence directory contains `smoke-server-result.txt` but **no** `smoke-server-last.log` (see A / `Get-ChildItem … *smoke*`).

5. **Naming strategy: snake_case rename vs revoked/no rename.**
   - `PORTING\FEATURE_LEDGER.md` → row B1: "Registry/asset/lang renaming to snake_case (`block_coal_generator`) … replaces r26 camelCase; `FMLMissingMappings` remap keeps r26 worlds" (status todo); rows F2, G2 "registry rename … to snake_case"; `API_DELTA.md` → `## 8` "`FMLMissingMappingsEvent` + `MissingMapping.remap` … (to be extended for the camelCase→snake_case remap)".
   - `PORTING\ASSUMPTIONS.md` → `## Naming decision (REVOKED — user curates)`: "**Existing r26 content keeps its current names** … No mass rename, no save-format change, no `FMLMissingMappings` table needed."
   - `PORTING\PORT_PLAN.md` → `## M1` step 4: "implement with the **r26 naming convention** (camelCase)".
   - `PORTING\PORTING_STATUS.md` line 6 labels M1 "Registry + assets modernization".

6. **Number of pending product decisions.**
   - `PORTING\PORTING_STATUS.md` → `## Blocked`: "Nothing hard. Three product decisions are pending (see `STATE.md`)."
   - `PORTING\STATE.md` → `## Pending user decisions` lists two items (curation list; r26 save compat noted "now a non-issue").

7. **Save-compat / r26 worlds.**
   - `PORTING\ASSUMPTIONS.md` → `## Mission parameters` "SAVE COMPAT": "**r26 1.8.9 worlds: yes**, via `FMLMissingMappingsEvent` remaps".
   - `PORTING\ASSUMPTIONS.md` → `## Naming decision (REVOKED…)`: "No mass rename … no `FMLMissingMappings` table needed."
   - `PORTING\FEATURE_LEDGER.md` → row B1 still requires the remap.

8. **Current version.**
   - `PORTING\STATE.md` / `PORTING\SLICE.md`: current `1.8.9-r28`.
   - `PORTING\PORTING_LOG.md` → `## SLICE 2b` (r31) and `PORTING\evidence\artifact-last.txt`: r31.

9. **`(BLOCKING)` flag promise vs content.**
   - `PORTING\ASSUMPTIONS.md` line 4: "Anything here that changes architecture is flagged **(BLOCKING)** and is also listed in `STATE.md`."
   - No `(BLOCKING)` marker is present in `ASSUMPTIONS.md`, and `STATE.md` contains no "(BLOCKING)" list. (Also `STATE.md` says "Blockers | none hard".)

---

## Q. Outdated / Deprecated Docs

- `PORTING\PORTING_STATUS.md` — snapshot from the M0 era; says M1 "not started" while M1 slices r28–r31 exist; "Three product decisions" vs two in `STATE.md`.
- `PORTING\FINAL_REPORT.md` — "Phase 0 complete, milestones M1–M9 pending" conflicts with `STATE.md` phases 0–3 passed; references missing `evidence/smoke-server-last.log`.
- `PORTING\STATE.md` — header "Updated: 2026-11-29 · session 1"; pins current milestone at r28 while the artifact is r31.
- `PORTING\SLICE.md` — still says M1-slice-1 (r28) although the log shows slices through r31.
- `PORTING\ASSUMPTIONS.md` — contains a self-marked `## Naming decision (REVOKED — user curates)` section whose decision contradicts ledger rows B1/B2/F2/G2.
- `actually additions\ActuallyAdditions-1.8.9\update\updateVersion.txt` — content `1.7.10-r21`, self-described fallback ("Don't change."); not the current fork version.
- `ActuallyAdditions-1.8.9\README.md` / `ActuallyAdditions-1.11.2\README.md` — point to external Minecraft Forum / CurseForge pages; contain no porting or version information.

---

*End of report.*
