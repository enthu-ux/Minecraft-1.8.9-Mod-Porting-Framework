# Mekanism Port Documentation Audit

Read-only audit of the Mekanism 1.7.10 → 1.8.9 port documentation tree under
`minecraft mods/mekanism/`. All findings cite an exact path (relative to `minecraft mods`) and
heading/line context. "NOT STATED" is used where a required fact is absent. Contradictions are
recorded verbatim and **not** resolved.

---

## A. Document Inventory Table

Paths are relative to `minecraft mods`. All files below were read in full unless noted.

| path | purpose / type | size | notes |
|---|---|---|---|
| `mekanism/PORTING/STATE.md` | Port state / living status doc | 2483 B | Mission, phase, gates, blockers, next action, session notes |
| `mekanism/PORTING/PORTING_STATUS.md` | Port status summary | 2412 B | Completed / In progress / Blocked / Not started; known-bugs table; verification ledger |
| `mekanism/PORTING/PORTING_LOG.md` | Per-change engineering log | 14188 B | BUILD-1..3, FIX-1..9, "Open / deferred". Largest doc |
| `mekanism/PORTING/FEATURE_LEDGER.md` | Subsystem ledger (A1..A31) | 4694 B | Columns ID/feature/source/risk/strategy/status/notes; "Top risks" |
| `mekanism/PORTING/TEST_MATRIX.md` | Verification matrix | 2885 B | A1..A31 rows, side/status; "Automated checks available now" |
| `mekanism/PORTING/USER_TEST_CHECKLIST.md` | Manual in-game test hand-off | 2486 B | Startup→world→items→machines→energy→rendering; bug template |
| `mekanism/PORTING/API_DELTA.md` | 1.7.10→1.8.9 delta + side-safety reference | 3197 B | Toolchain/classpath table, `@SideOnly` rules, symbol mapping list |
| `mekanism/PORTING/ASSUMPTIONS.md` | Parameters + logged assumptions | 2903 B | Parameter table + 5 numbered assumptions |
| `mekanism/PORTING/BUILD_AND_DEPLOY.md` | Build/deploy/smoke-test runbook | 3547 B | Env, build cmds, deploy receipt + SHA-256, asset linter, smoke test |
| `mekanism/Mekanism-1.7.10/README.md` | Upstream mod README (reference) | 2524 B | About/licence MIT/credits |
| `mekanism/Mekanism-1.8.9/README.md` | Upstream mod README (port tree) | 3267 B | About/licence MIT/credits; forum link points at 1.6.4 topic |
| `mekanism/Mekanism-1.7.10/docs/Development.md` | Upstream dev doc | 1174 B | Says "developed for Minecraft 1.7.10"; Gradle 1.12 |
| `mekanism/Mekanism-1.8.9/docs/Development.md` | Upstream dev doc (port tree) | 1174 B | **Identical text to 1.7.10 version**, still says "Minecraft 1.7.10" |
| `mekanism/RedstoneFlux-API-1.8-master/README.md` | Bundled dependency README (noise-adjacent) | 572 B | CoFH RF API repackage note; not port-authored |
| `mekanism/PORTING/evidence/runServer-stdout.log` | Test evidence (build/run stdout) | 3605 B | BUILD SUCCESSFUL; `:runServer`; no `Done (` line captured in this file |
| `mekanism/PORTING/evidence/runServer-stderr.log` | Test evidence (compile warnings) | 2715 B | Deprecated/unsafe API + `sun.misc` warnings only |

### Noise (excluded from audit per instructions)

| path | reason excluded |
|---|---|
| `mekanism/RedstoneFlux-API-1.8-master/LICENSE - LGPLv3.txt` | License file |
| `mekanism/Mekanism-1.7.10/src/api/java/ic2/api/energy/usage.txt` | Java-API usage doc (IC2) |
| `mekanism/Mekanism-1.8.9/src/api/java/ic2/api/energy/usage.txt` | Java-API usage doc (IC2), duplicate |
| `mekanism/Mekanism-1.7.10/src/api/java/li/cil/oc/api/README.md` | Java-API doc (OpenComputers) |
| `mekanism/Mekanism-1.8.9/src/api/java/li/cil/oc/api/README.md` | Java-API doc (OpenComputers), duplicate |
| `mekanism/Mekanism-1.7.10/src/api/java/micdoodle8/mods/galacticraft/api/API-Usage.txt` | Java-API usage doc (Galacticraft) |
| `mekanism/Mekanism-1.8.9/src/api/java/micdoodle8/mods/galacticraft/api/API-Usage.txt` | Java-API usage doc (Galacticraft), duplicate |
| `mekanism/Mekanism-1.8.9/run/eula.txt` | Generated runtime file |
| `mekanism/Mekanism-1.8.9/run/config/mekanism/BoxBlacklist.txt` | Generated config |
| `mekanism/Mekanism-1.8.9/run/crash-reports/crash-2026-11-14_11.56.18-server.txt` | Crash log (evidence, not documentation) |
| `mekanism/Mekanism-1.8.9/run/crash-reports/crash-2026-11-14_12.31.56-server.txt` | Crash log (evidence) |
| `mekanism/Mekanism-1.8.9/run/crash-reports/crash-2026-11-14_12.38.45-server.txt` | Crash log (evidence) |
| `mekanism/Mekanism-1.8.9/run/logs/*` | Runtime logs (not listed individually) |
| `*.java`, `*.gradle`, gradle wrapper | Source/build, not documentation |

Non-documentation tooling referenced by the docs (not prose docs, listed for traceability):
`mekanism/PORTING/asset-lint.ps1` (3728 B), `mekanism/PORTING/smoke-test.ps1` (7484 B),
`mekanism/PORTING/rcon.py` (1849 B).

---

## B. Mod Facts

- **Mod name**: "Mekanism / `Mekanism` (+ `MekanismGenerators`, `MekanismTools`)" —
  `mekanism/PORTING/ASSUMPTIONS.md`, heading "Assumptions made (logged, reversible)", parameter table row `MOD_NAME / MOD_ID`.
- **Original MC version**: 1.7.10. `mekanism/PORTING/STATE.md`, heading "Mission": "Port **Mekanism** from **1.7.10** to **Minecraft 1.8.9 / Forge 11.15.1.2318**."
- **Target MC version**: 1.8.9 / Forge 11.15.1.2318. `mekanism/PORTING/ASSUMPTIONS.md`, table row `TARGET`: "MC 1.8.9, Forge **11.15.1.2318**, MCP **stable_22**, JDK 8, ForgeGradle 2.1, Gradle 2.7".
- **Upstream source version**: the original author's abandoned, unreleased 1.8.9 branch is the real source tree.
  - `mekanism/PORTING/STATE.md`, "Mission": "This is *not* a green-field port: `Mekanism-1.8.9/` is the original author's abandoned, unreleased 1.8.9 branch. It builds and is mostly functional, but it is buggy and has missing features. Work is **continuation + repair**, not a rewrite."
  - `mekanism/PORTING/ASSUMPTIONS.md`, `SOURCE_LOCATION`: "`Mekanism-1.8.9/` (real sources, 1406 Java files). `Mekanism-1.7.10/` is the 1.7.10 reference."
  - `mekanism/PORTING/ASSUMPTIONS.md`, `SOURCE_VERSION (A)`: "1.7.10 (reference) → **continuation target already 1.8.9**" (single cell mixes reference and target; see §P).
- **PORT STATUS** (exact quotes):
  - `mekanism/PORTING/STATE.md`, "Current phase": "Phase 4 (implementation loop) in progress — currently fixing **P0 dedicated-server crashes**."
  - `mekanism/PORTING/STATE.md`, "Blockers / open P0 items": "**None remaining.** Startup crashes and every client-facing issue you have reported so far are fixed and in-game verified: P0-1..P0-5 (FIX-1..FIX-5), teleporter missingno (FIX-6), portable-teleporter disconnect (FIX-7), Factory Installer unusable machine (FIX-8, **user-confirmed fixed**). Dropbox/update code removed (FIX-9). Smoke test passes; asset linter clean; jars deployed."
  - `mekanism/PORTING/PORTING_STATUS.md`, "Completed": "Dedicated-server boot; all three modules load." and "4 P0 crash fixes + 3 build fixes (see PORTING_LOG.md)."
  - `mekanism/PORTING/PORTING_STATUS.md`, "In progress": "Dedicated-server smoke test hardening (`PORTING/smoke-test.ps1`, `PORTING/rcon.py`)." / "First user-visible deployment for in-game testing."
  - `mekanism/PORTING/PORTING_STATUS.md`, "Blocked": "(none currently)".
  - `mekanism/PORTING/PORTING_STATUS.md`, "Not started": "Client rendering/asset parity audit…; Per-feature gameplay parity (user-driven bug list); Multipart/transmitter subsystem audit…; World gen / multiblock / networking verification; Release-artifact test in a real non-dev Prism install (after deploy)."
- **Overall strategy classification** — `mekanism/PORTING/FEATURE_LEDGER.md`, intro: "The port already exists end-to-end, so most rows are `verify` … rather than `reimplement`. Class A (1.6–1.8.8 → 1.8.9) overall, with a partially-migrated multipart layer (ForgeMultipart → MCMultiPart)."

---

## C. Implemented Subsystems

Sourced from `mekanism/PORTING/FEATURE_LEDGER.md` (status column) and `mekanism/PORTING/TEST_MATRIX.md` (status column). Status values are the docs' own labels; "unknown" is not implementation.

| ID | subsystem | FEATURE_LEDGER status | TEST_MATRIX status |
|---|---|---|---|
| A1 | bootstrap / `@Mod`, proxies, preInit/init/postInit | working | PASS |
| A2 | coremod `LoadingHook` | working | PASS |
| A3 | config system | working | PASS |
| A4 | block/item registries | fixed | PASS |
| A5 | TEs + registration | fixed | PASS |
| A7 | RF (cofh) integration | fixed | PASS |
| A6 | energy network | unknown | TODO |
| A8 | BuildCraft/IC2/other integrations | unknown | N/A |
| A9 | gas system | unknown | TODO |
| A10 | infuse system | unknown | TODO |
| A11–A31 | transmitters, multipart, multiblocks, machines, chemical machines, recipes, ore dict, GUI/containers, networking, entities, chunkloading, security/frequency, worldgen, commands, keybinds, sounds, JEI, rendering, lang, generators, tools | unknown | TODO (A24 commands = `AUTO (smoke)`) |

Cite: `mekanism/PORTING/FEATURE_LEDGER.md` table rows A1–A31; `mekanism/PORTING/TEST_MATRIX.md` table rows A1–A31.

Note: `mekanism/PORTING/TEST_MATRIX.md`, heading "Automated checks available now", lists only smoke test / reobf / jar scan as available; the FEATURE_LEDGER rows marked "unknown" are **not** claimed as implemented.

---

## D. Completed Milestones

- `mekanism/PORTING/PORTING_STATUS.md`, "Completed": "Phase 0 toolchain: JDK 8 + Gradle 2.7 wrapper + ForgeGradle 2.1, offline."; "Phase 0 license: MIT, credited."; "Phase 1 inventory: module structure, registries, proxies, coremod, assets, multipart."; "Phase 2/3 delta + plan at subsystem level."; "Build green; release jars produced."; "Dedicated-server boot; all three modules load."; "Reobfuscation verified."; "4 P0 crash fixes + 3 build fixes (see PORTING_LOG.md)."
- `mekanism/PORTING/STATE.md`, "Last passed gate": "Phase 0 gate: license cleared (MIT), toolchain proven (compiles + server boots)." / "P0 gate: dedicated server boots clean and loads all 3 modules."
- `mekanism/PORTING/STATE.md`, "Current phase": "Phase 0 (preflight) and Phase 1 (inventory) effectively complete. Phase 2/3 (delta + plan) done at subsystem level."
- Change-level completions: `mekanism/PORTING/PORTING_LOG.md` sections BUILD-1, BUILD-2, BUILD-3, FIX-1 … FIX-9 (each documents an original→problem→implementation→test→impact chain).

---

## E. Remaining/Incomplete Milestones

- `mekanism/PORTING/PORTING_STATUS.md`, "In progress": "Dedicated-server smoke test hardening…"; "First user-visible deployment for in-game testing."
- `mekanism/PORTING/PORTING_STATUS.md`, "Not started": client rendering/asset parity audit; per-feature gameplay parity; multipart/transmitter audit; world gen / multiblock / networking verification; release-artifact test in a real non-dev Prism install.
- `mekanism/PORTING/FEATURE_LEDGER.md`: A6, A9, A10, A11–A31 all status "unknown"; "Top risks (§ Phase 1)" items 1–5 remain candidates.
- `mekanism/PORTING/PORTING_LOG.md`, "Open / deferred (documented, not yet changed)": "**PartSidedPipe / Gas / InfuseType**: contain client-only types (`TextureAtlasSprite`, `OBJProperty`) in signatures/fields. Lazy resolution means they have **not** crashed the server so far; to be verified as more of the server path is exercised."
- `mekanism/PORTING/TEST_MATRIX.md`: 25 rows listed as `TODO` (A6, A9–A23, A25–A31) plus A8 `N/A`.

---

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

## H. Unresolved Technical Questions / Assumptions / Risks

- `mekanism/PORTING/ASSUMPTIONS.md`, "Assumptions made (logged, reversible)": 1) Forge switched from `11.15.1.1902` to `11.15.1.2318`; 2) `api` source-set output "is not on the runtime classpath / not in the jar"; 3) "`@SideOnly` is not safe on static fields with initializers"; 4) "Upstream 1.8.9 shares the same bugs… genuine port defects, not local corruption"; 5) "`MekanismAll-*.jar` … is **not** a deployment artifact; the three split jars are."
- `mekanism/PORTING/FEATURE_LEDGER.md`, "Top risks (§ Phase 1)": (1) client-only leakage into server-loaded classes, remaining candidates `Gas`, `InfuseType`, `PartSidedPipe`; (2) partially migrated multipart layer; (3) dedicated-server-authored logic; (4) rendering/assets parity; (5) networking/GUI sync correctness.
- `mekanism/PORTING/PORTING_LOG.md`, "Open / deferred": PartSidedPipe/Gas/InfuseType "to be verified as more of the server path is exercised"; **NET-1** marked "resolved by FIX-9".
- Unverified claim: `mekanism/PORTING/ASSUMPTIONS.md` assumption 4 (upstream shares same bugs) is stated as "checked against GitHub `1.8.9` branch" but no evidence file is cited in the doc.
- Open question implied by `mekanism/PORTING/TEST_MATRIX.md`: all BOTH/USER rows remain `TODO`; correctness of those subsystems is NOT established.

---

## I. Architecture Decisions

- **Split `cofhapi` source set** for the runtime-required RF API — `mekanism/PORTING/PORTING_LOG.md`, "BUILD-3"; rationale: `api` output is compile-only and not shipped, while `cofh.api.energy.IEnergyHandler` "is required at runtime".
- **Client-only code relocated to client proxy classes** rather than annotated — `PORTING_LOG.md` FIX-1/FIX-2; rationale in `ASSUMPTIONS.md` assumption 3 and `API_DELTA.md` "FML `SideTransformer` rules".
- **Server-only smoke testing; never launch the client** — `mekanism/PORTING/STATE.md`, "Session notes": "Never use `runClient` (user directive). Server-side smoke test only; user does in-game testing."; `BUILD_AND_DEPLOY.md`, "Smoke test" blockquote.
- **Offline-first build** via `file://` `PORTING/localrepo` and Gradle `--offline` — `BUILD_AND_DEPLOY.md`, "Environment"; `PORTING_LOG.md` BUILD-1.
- **Delete stale `dependancies.info` and all Dropbox/update/donator code** — `PORTING_LOG.md` FIX-4, FIX-9.
- **Reobfuscation discipline** — `BUILD_AND_DEPLOY.md`, "Reobfuscation / jar verification": `javap -p` expect `func_*`, no dev names; no `dependancies.info`; no test/probe classes; `mcmod.info` 1.8.9.
- **`shouldRefresh` identity-property rule** to force client TE refresh on state-only block changes — `PORTING_LOG.md` FIX-8.
- **Main-thread scheduling for network→GUI work** — `PORTING_LOG.md` FIX-7.

---

## J. Testing Procedures and Results

Procedures documented:
- `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Build": `.\gradlew.bat coreJar toolsJar generatorsJar --offline --console=plain`.
- `BUILD_AND_DEPLOY.md`, "Asset linter (Phase 5 step 7)": `asset-lint.ps1` case-sensitive scan of blockstate/model JSON + CTM names; "Currently: **0 missing** (372 JSON files)."
- `BUILD_AND_DEPLOY.md`, "Smoke test (server-side, no client launch)": headless dedicated server in `Mekanism-1.8.9\run\`; waits for `Done (`; RCON battery (`forge tps`, `list`, `mk`, `mk help`, `mk debug`, `time query gametime`); asserts logs; evidence to `PORTING/evidence/`; `rcon.py` retries ~30 s.
- `mekanism/PORTING/TEST_MATRIX.md`: legend SRV/CL/BOTH, AUTO/USER/STATIC; per-row verification and status.
- `mekanism/PORTING/USER_TEST_CHECKLIST.md`: manual checklist sections 0–4 + bug-report template.

Results claimed:
- `mekanism/PORTING/PORTING_STATUS.md`, "Verification ledger (evidence)": compiles `BUILD SUCCESSFUL`; reobfuscated `func_145839_a`; server boots `Done (2.200s)!`, `Mod loaded.`; modules `Loaded MekanismGenerators module.` / `Loaded MekanismTools module.`; device jar contents clean.
- `mekanism/PORTING/STATE.md`, "What works right now (evidence)": smoke test "→ **PASS**: boot + RCON battery (`forge tps`=20 TPS, `list`, `mk`/`mk help`/`mk debug`, `time query gametime`), no classloading/invalid-side errors."
- `mekanism/PORTING/TEST_MATRIX.md`: A1–A5, A7 = PASS (SRV); A24 = `AUTO (smoke)`; all other rows TODO/N/A.

Evidence files actually present and read:
- `mekanism/PORTING/evidence/runServer-stdout.log`: ends with "BUILD SUCCESSFUL", `:runServer`, ForgeGradle 2.1.3 banner. It does **not** contain the asserted `Done (` string (the `Done (2.200s)!` claim is cited by the docs as being in `run/logs/latest.log`, which was not part of this doc set).
- `mekanism/PORTING/evidence/runServer-stderr.log`: only deprecation/`sun.misc` warnings, "7 warnings".

NOT STATED: no smoke-test PASS/FAIL text file is present in `PORTING/evidence/`; only `runServer-stdout.log` and `runServer-stderr.log` exist.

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

## L. Duplicate Information

- The same defect→fix narrative appears in `PORTING_LOG.md` (FIX-1..FIX-9), `PORTING_STATUS.md` "Known bugs / issues", `STATE.md` "Blockers / open P0 items", and `FEATURE_LEDGER.md` rows A4/A5/A7.
- Toolchain facts duplicated: `ASSUMPTIONS.md` "Toolchain facts discovered" ↔ `BUILD_AND_DEPLOY.md` "Environment" ↔ `STATE.md` "Session notes" (JDK path, Gradle 2.7, Forge 2318, decompiled sources path `..\Friendly-Chests-1.8.9\build\tmp\recompileMc\sources` appears in `ASSUMPTIONS.md` and `API_DELTA.md` and `STATE.md`).
- Server boot evidence duplicated: `PORTING_STATUS.md` "Verification ledger" ↔ `STATE.md` "What works right now" (both quote `Done (2.200s)!` and module loads).
- Test scope duplicated: `TEST_MATRIX.md` A1–A31 ↔ `USER_TEST_CHECKLIST.md` sections 0–4 ↔ `FEATURE_LEDGER.md` A1–A31.
- The `MekanismAll` non-deployment statement appears in `BUILD_AND_DEPLOY.md` "Build" and `ASSUMPTIONS.md` assumption 5.
- Upstream README/Development content duplicated: `Mekanism-1.7.10/docs/Development.md` and `Mekanism-1.8.9/docs/Development.md` are byte-identical in content (both 1174 B).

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

## P. Contradictory Statements

> Recorded verbatim; not resolved.

1. **Asset linter existence**
   - `mekanism/PORTING/TEST_MATRIX.md`, "Automated checks available now": "Asset linter — **not yet written** (needed for Phase 5 step 7)."
   - `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Asset linter (Phase 5 step 7)": "`powershell ... PORTING\asset-lint.ps1` … Currently: **0 missing** (372 JSON files)."
   - `mekanism/PORTING/PORTING_LOG.md`, FIX-6: "Built the **asset linter** (`PORTING/asset-lint.ps1`) which flags exactly these case mismatches".

2. **`/mk version` presence**
   - `mekanism/PORTING/FEATURE_LEDGER.md`, row A24: "`/mk version` casts sender to EntityPlayer".
   - `mekanism/PORTING/PORTING_LOG.md`, FIX-9: "removed `/mk version|latest|news`".

3. **Deployment / test stage**
   - `mekanism/PORTING/PORTING_STATUS.md`, "In progress": "**First user-visible deployment** for in-game testing."
   - `mekanism/PORTING/STATE.md`, "What works right now (evidence)": "Release jars produced and **deployed to the Prism instance** (see BUILD_AND_DEPLOY.md)." and "Blockers" lists P0-7/P0-8 as "in-game verified" / "user-confirmed fixed".

4. **Count of P0 fixes**
   - `mekanism/PORTING/PORTING_STATUS.md`, "Completed": "**4 P0 crash fixes** + 3 build fixes (see PORTING_LOG.md)."
   - `mekanism/PORTING/PORTING_STATUS.md`, "Known bugs / issues": lists P0-1 through P0-9 (nine P0 items).

5. **1.8.9 development doc states 1.7.10**
   - `mekanism/Mekanism-1.8.9/docs/Development.md`, line 3: "Mekanism is developed for Minecraft 1.7.10 using Minecraft Forge."
   - `mekanism/Mekanism-1.8.9/README.md`, line 1: "# Mekanism for Minecraft 1.8.9 #"

6. **Gradle version**
   - `mekanism/Mekanism-1.8.9/docs/Development.md`, "Prerequisites": "Gradle - Version 1.12 is known to work".
   - `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Environment": "Gradle: 2.7 (wrapper, copied from `..\1.8.9fix`)".

7. **STATE "last updated" vs content**
   - `mekanism/PORTING/STATE.md`, line 3: "Last updated: 2026-11-14 (Phase 0/1 recon + first P0 crash-fix pass)".
   - Same file, "Blockers / open P0 items": describes FIX-7/FIX-8 as user-verified and FIX-9 done, i.e. content beyond "first P0 crash-fix pass".

8. **Crash evidence jar vs documented deploy artifact**
   - `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Build": "`MekanismAll-<ver>.jar` is the combined dev jar and is **not** deployed."
   - `mekanism/Mekanism-1.8.9/run/crash-reports/crash-2026-11-14_11.56.18-server.txt` and `…12.31.56…`/`…12.38.45…`: the loaded mod list shows `Mekanism{9.0.1} … (MekanismAll-1.8.9-9.0.1.homebaked.jar)` and `MekanismGenerators`/`MekanismTools` from the same combined jar.

9. **SOURCE_VERSION cell ambiguity**
   - `mekanism/PORTING/ASSUMPTIONS.md`, table: "`SOURCE_VERSION (A)` | 1.7.10 (reference) → **continuation target already 1.8.9**" (one row holds both the original and the target as the "source version").

---

## Q. Outdated / Deprecated Docs

- `mekanism/PORTING/TEST_MATRIX.md`, "Automated checks available now" — asset-linter line is stale (contradicted by BUILD_AND_DEPLOY.md and PORTING_LOG.md FIX-6).
- `mekanism/PORTING/FEATURE_LEDGER.md`, row A24 — references the removed `/mk version` command (PORTING_LOG FIX-9).
- `mekanism/Mekanism-1.8.9/docs/Development.md` — entire document describes 1.7.10 development and Gradle 1.12; it is a byte-for-byte duplicate of the 1.7.10 doc and was not updated for the port tree.
- `mekanism/PORTING/PORTING_STATUS.md`, "Completed" count "4 P0 crash fixes" — superseded by the nine-row known-bugs table.
- `mekanism/PORTING/PORTING_STATUS.md`, "In progress" "First user-visible deployment" — superseded by `STATE.md` "deployed … user-verified".
- `mekanism/PORTING/STATE.md` header "Last updated: 2026-11-14 (Phase 0/1 recon + first P0 crash-fix pass)" — stale relative to its own body.
- `mekanism/Mekanism-1.7.10/README.md` and `mekanism/Mekanism-1.8.9/README.md`, line 5 — both link a forum topic titled "...164-mekanism-557..." (i.e. MC 1.6.4/1.7-era), not current for 1.8.9.
- `mekanism/PORTING/ASSUMPTIONS.md`, line 3: "Filled in from the repo/brief because section 0 was partly blank." — flags that the source brief was incomplete; treat the parameter table as reconstructed.
- `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Deploy receipt (latest)" — lists superseded prior hashes "`C35DDA2B…` → `D838BC4C…` → `492D4B27…` → `1EF5353B…`"; only the latest 3 hashes are current.
- `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Asset linter" phrase "(Phase 5 step 7)" and `TEST_MATRIX.md` "(needed for Phase 5 step 7)" — phase naming is not reconciled with STATE's "Phase 0/1 … Phase 2/3 … Phase 4" progression.
