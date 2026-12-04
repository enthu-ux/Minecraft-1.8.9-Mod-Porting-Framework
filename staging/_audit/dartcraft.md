# DartCraft Port Documentation Audit

Read-only audit. No existing file was modified, moved, renamed, or deleted. Findings below are transcribed from the documents as written; contradictions are reported, never resolved. Paths are relative to `minecraft mods`.

---

## A. Document Inventory Table

All `.md` and prose `.txt` under `DartCraft-1.8.9` (excluding `build/`, `.gradle/`, `run/`, and `src/main/resources/`).

| Path (relative to `minecraft mods`) | Purpose / type | Size (bytes) | Notes |
|---|---|---|---|
| `DartCraft-1.8.9/docs/PORTING_STATUS.md` | status | 10,453 | "read this first"; carry-over status text dated 2026-10-04 but content reaches 2026-12-03 |
| `DartCraft-1.8.9/docs/HANDOFF.md` | handoff | 7,711 | session handoff; §1 current block, §2 layout/toolchain, §3 rules, §4 git log |
| `DartCraft-1.8.9/docs/MILESTONES.md` | plan | 11,801 | exactly 12 milestones, dependency-ordered; binding workflow |
| `DartCraft-1.8.9/docs/PORTING_LOG.md` | log | 70,325 | largest doc; dated entries 2026-09-20 → 2026-12-03 + "Standing rules" |
| `DartCraft-1.8.9/docs/SOURCE_MAP.md` | architecture / reference | 19,468 | 1.5.2 class → 1.8.9 status table per milestone |
| `DartCraft-1.8.9/docs/TESTING.md` | testing | 15,798 | per-milestone checklists; "Never mark VERIFIED without evidence" |
| `DartCraft-1.8.9/docs/KNOWN_ISSUES.md` | bug-list | 6,509 | Open / Closed; `(?/!/VERIFIED)` markers |
| `DartCraft-1.8.9/docs/DEVIATIONS.md` | assumptions / decisions | 8,936 | 22 intentional, user-approved deviations |
| `DartCraft-1.8.9/docs/M01_FEASIBILITY.md` | plan / evidence | 3,139 | Phase A; verdict FEASIBLE + 5 deviations |
| `DartCraft-1.8.9/docs/M02_FEASIBILITY.md` | plan / evidence | 3,476 | verdict FEASIBLE |
| `DartCraft-1.8.9/docs/M03_FEASIBILITY.md` | plan / evidence | 6,406 | verdict FEASIBLE; message design table |
| `DartCraft-1.8.9/docs/M04_FEASIBILITY.md` | plan / evidence | 4,197 | verdict FEASIBLE; 28-upgrade/material audit tables |
| `DartCraft-1.8.9/docs/M05_FEASIBILITY.md` | plan / evidence | 4,302 | verdict FEASIBLE with one re-scope |
| `DartCraft-1.8.9/docs/M06_FEASIBILITY.md` | plan / evidence | 13,825 | verdict FEASIBLE; tool/transmute audit tables |
| `DartCraft-1.8.9/docs/M07_FEASIBILITY.md` | plan / evidence | 10,024 | verdict FEASIBLE; armor/movement audit |
| `DartCraft-1.8.9/docs/M08_FEASIBILITY.md` | plan / evidence | 8,079 | verdict FEASIBLE; compat-decoupling design; three dated UPDATE notes |
| `DartCraft-1.8.9/docs/M09_FEASIBILITY.md` | plan / evidence | 3,787 | verdict FEASIBLE |
| `DartCraft-1.8.9/docs/M10_FEASIBILITY.md` | plan / evidence | 2,526 | verdict FEASIBLE |
| `DartCraft-1.8.9/docs/M11_FEASIBILITY.md` | plan / evidence | 2,447 | verdict DEFER; later marked "verdict SUPERSEDED" |
| `DartCraft-1.8.9/docs/M12_FEASIBILITY.md` | plan / evidence | 19,342 | verdict FEASIBLE boundary-first; Phase B update |
| `DartCraft-1.8.9/reference/PROVENANCE.md` | evidence / reference | 1,132 | "1.5.2 ground truth (read-only)"; source inventory |
| `DartCraft-1.8.9/reference/DartCraft_Changelog.txt` | reference (upstream mod changelog) | 60,402 | Beta 0.1.20 → 0.1.00 entries; upstream DartCraft history |

### Excluded as noise (listed separately, not audited)

Licenses:
- `DartCraft-1.8.9/reference/minecraft 1.5.2 mappings/LICENSE.txt` (license, 1,050 bytes)
- `DartCraft-1.8.9/reference/minecraft 1.5.2 mappings/docs/fernflower/license_en.txt` (license, 1,892 bytes)

Minecraft mappings docs / readmes:
- `DartCraft-1.8.9/reference/minecraft 1.5.2 mappings/docs/fernflower/readme.txt` (fernflower readme, 4,443 bytes)
- `DartCraft-1.8.9/reference/minecraft 1.5.2 mappings/docs/README-ECLIPSE.txt` (MCP readme, 338 bytes)
- `DartCraft-1.8.9/reference/minecraft 1.5.2 mappings/docs/README-FF.txt` (MCP readme, 2,743 bytes)
- `DartCraft-1.8.9/reference/minecraft 1.5.2 mappings/docs/README-MCP.TXT` (MCP readme, 17,578 bytes)
- `DartCraft-1.8.9/reference/minecraft 1.5.2 mappings/docs/README-LINUX` (MCP readme, 394 bytes)
- `DartCraft-1.8.9/reference/minecraft 1.5.2 mappings/docs/README-OSX` (MCP readme, 322 bytes)

Texture placeholder / animation `.txt`:
- `DartCraft-1.8.9/reference/decompiled-1.5.2-mods-Dartcraft/textures/items/liquidForce.txt` (150 bytes; frame strip `0*2`…`31*2`)

Non-prose (not documentation): all `*.java`, `build.gradle`, `gradlew`, `gradlew.bat`, `*.json`, `*.lang`, `mcmod.info`, `pack.mcmeta`.

---

## B. Mod Facts

| Fact | Value | Citation (file — heading) |
|---|---|---|
| Mod name | DartCraft | `DartCraft-1.8.9/reference/PROVENANCE.md` — body line 4: "Mod: DartCraft `Beta 0.1.20`"; `DartCraft-1.8.9/docs/MILESTONES.md` — title |
| Original MC version | 1.5.2 | `DartCraft-1.8.9/docs/MILESTONES.md` — title: "# MILESTONES — DartCraft 1.5.2 Beta 0.1.20 → 1.8.9" |
| Target MC version | 1.8.9 | `DartCraft-1.8.9/docs/HANDOFF.md` — "§ 2. Repository layout & toolchain": "MC 1.8.9-11.15.1.2318, stable_22, JDK 8" |
| Upstream source version | `Beta 0.1.20` | `DartCraft-1.8.9/reference/PROVENANCE.md` — body: "Mod: DartCraft `Beta 0.1.20` (`bluedart/DartCraft.java:23-36`)" |
| Target build toolchain | ForgeGradle 2.1, Gradle 2.7, JDK 8, stable_22, 1.8.9-11.15.1.2318 | `DartCraft-1.8.9/docs/HANDOFF.md` — "§ 2. Repository layout & toolchain" |
| Test jar name | `DartCraft-1.8.9-0.1.20-1.8.9.jar` | `DartCraft-1.8.9/docs/HANDOFF.md` — "§ 2. Repository layout & toolchain" |

### Current PORT STATUS (quoted per claim; NOT resolved)

- `DartCraft-1.8.9/docs/PORTING_STATUS.md` — § "PORTING_STATUS — read this first" / "## Where we are (2026-10-04, M01–M07 `milestone` committed; M08+M09+M10 batch committed; M08 machine-render polish in progress)": "M01–M07: DONE, `milestone 05` (`2c0c3af`), `milestone 06` (`dec5d7d`, provisional — user short on time, bugs deferred) committed."
- Same heading: "M08+M09+M10: `port:` (`a5c51a3`, jar `94A19B6E` hash-matched) + `docs:` (`d70a844`) committed. NO `milestone` markers".
- Same heading: "Git: branch `master`. Next: user verdict on the machine renders + rest of the M08–M10 batch → polish loop → M12 Phase A (compat + hardening + audit)."
- Same file — "## What has been tested": "**2026-12-03:** the GUI side-tabs were rewritten on the real TE 1.8.9 CoFH tab framework ... jar `F935907D`, hash-matched, smoke PASS; awaiting verdict."
- Same file — "## Files currently being modified": "**M12 Phase B started 2026-12-03 with BuildCraft** (jar `BB4E0515`) ... **MJ power landed the same day** (jar `60B635D7`)".
- `DartCraft-1.8.9/docs/HANDOFF.md` — "§ 1 SESSION HANDOFF": "> CURRENT (2026-10-04, M08 machine-render polish — UNCOMMITTED):" and "Verdicts on `0AAC9E5D` AND `F935907D` are PENDING".
- `DartCraft-1.8.9/docs/HANDOFF.md` — "§ 1": "M12 Phase B STARTED 2026-12-03 with **BuildCraft**" and "M12 Phase B **MJ power DONE 2026-12-03** (jar `60B635D7`)".
- `DartCraft-1.8.9/docs/MILESTONES.md` — M01–M03 headers marked "[DONE, `milestone 0x` committed]"; M12 header "[Phase A DONE 2026-12-03]".
- `DartCraft-1.8.9/docs/KNOWN_ISSUES.md` — "## Open": "7. (?) Shimmer ~95% ..." and "6. (PARTIAL) Power APIs. **BuildCraft MJ DONE 2026-12-03**".

> The documents do not present one single canonical status line; status is distributed across four files whose dates and claims differ (see §P).

---

## C. Implemented Subsystems (path / heading)

Source: `DartCraft-1.8.9/docs/SOURCE_MAP.md` (status tables) and `DartCraft-1.8.9/docs/PORTING_STATUS.md` § "Key discoveries" / "Files currently being modified".

- Bootstrap, proxies, creative tab, `DartAPI` boundary, wrench dismantle, TileBox — `SOURCE_MAP.md` § "M01 — bootstrap & wrench".
- Item models, TileBox renderer, sounds baseline — `SOURCE_MAP.md` § "M02 — models, TileBox render, sounds".
- Networking (15 message classes, discriminators 0–14) — `SOURCE_MAP.md` § "M03 — Networking"; `M03_FEASIBILITY.md` § "3. Message design".
- Upgrade core / shared utils (`api/*`, `utils/*`) — `SOURCE_MAP.md` § "M04 — Upgrade core & shared utils".
- Blocks & worldgen (ore, force trees, worldgen, regen) — `SOURCE_MAP.md` § "M05 — Blocks & worldgen".
- Tools, rods & transmutations — `SOURCE_MAP.md` § "M06 — Tools, rods & transmutations".
- Armor, flight & movement — `SOURCE_MAP.md` § "M07 — Armor, flight & movement".
- Tiles / machines / GUIs (engine TESR, infuser/frame baked, GUI side-tabs) — `SOURCE_MAP.md` § "M08 — Tiles, machines & GUIs"; `DEVIATIONS.md` #18 and #22.
- Storage, entities & FX — `SOURCE_MAP.md` § "M09 — Storage, entities & FX".
- Handlers, commands & triggers — `SOURCE_MAP.md` § "M10 — Handlers, commands & triggers".
- BuildCraft compat module + MJ power — `SOURCE_MAP.md` § "M12 — ..." rows for `BuildCraftCompat` and `utils/MyPowerProvider`; `PORTING_STATUS.md` § "Files currently being modified".
- Full Config — NOT STATED as complete; `SOURCE_MAP.md` § "M12" row `core/Config.java`: "WIP ... first slice DONE ...; rest of the keys TODO (B1)".

Not implemented / deferred: M11 transport pipes (`SOURCE_MAP.md` § "M11 — Transport pipes (UNBLOCKED ... no code yet)"); the remaining 12 `integration/*` compat modules (`SOURCE_MAP.md` § "M12": "TODO as ports arrive"); JEI plugin (`SOURCE_MAP.md` § "M12": "TODO (Phase B3)").

---

## D. Completed Milestones

"Completed" is reported as the documents state it; nothing is assumed.

- M01 — `MILESTONES.md` § "M01 — Bootstrap & wrench slice [DONE, `milestone 01` committed]".
- M02 — `MILESTONES.md` § "M02 — Item models, TileBox renderer, sounds baseline [DONE, `milestone 02` committed]".
- M03 — `MILESTONES.md` § "M03 — Networking [DONE, `milestone 03` committed]".
- M04 — `MILESTONES.md` § "M04" has no status marker; `TESTING.md` § "M04 — Upgrade core (jar `33E2FF64`) — PASS (user: "everything behave as before")".
- M05 — `MILESTONES.md` § "M05" is "[RESCOPED ... user test pending]"; `TESTING.md` § "M05 — Blocks & worldgen ... — AWAITING retest".
- M06 — `MILESTONES.md` § "M06" has no status marker; `TESTING.md` § "M06 — Tools, rods & transmutations ... — AWAITING user test" (one crash-fix smoke PASS).
- M07 — `MILESTONES.md` § "M07" has no status marker; `TESTING.md` § "M07 ... — AWAITING user test" (server smoke PASS).
- M08+M09+M10 — `TESTING.md` § "M08+M09+M10 — batch (jar `94A19B6E`) — AWAITING user test"; `PORTING_STATUS.md` § "Where we are": committed as `port:`/`docs:` with "NO `milestone` markers".
- M11 — `MILESTONES.md` § "M11"; only deliverable is a verdict (`M11_FEASIBILITY.md` § "3. Decision": "M11 delivers NO code").
- M12 Phase A — `MILESTONES.md` § "M12 — ... [Phase A DONE 2026-12-03: `docs/M12_FEASIBILITY.md`]".

---

## E. Remaining / Incomplete Milestones

- M05 open verdicts — `TESTING.md` § "M05 — Blocks & worldgen": unchecked "Night (time 18000): SINGLE set of dots..." and "Join clean: creative tab shows no brick/slab/stair/double entries".
- M06 full matrix untested — `PORTING_STATUS.md` § "What has been tested": "Full matrix untested — bugs expected, fix on report."
- M07 untested — `PORTING_STATUS.md` § "What has been tested": "M07: untested code (armor/flight/movement). Server smoke PASS (preInit clean)."
- M08–M10 batch untested — `PORTING_STATUS.md` § "What has been tested": "M08+M09+M10: untested code. Server smoke PASS ...".
- M08 machine render + GUI-tab verdicts pending — `HANDOFF.md` § "1": "Verdicts on `0AAC9E5D` AND `F935907D` are PENDING".
- M11 pipes — `SOURCE_MAP.md` § "M11 — Transport pipes (UNBLOCKED 2026-12-03: BC 1.8.9 port exists; no code yet)".
- M12 remainder — `M12_FEASIBILITY.md` § "9. Deferred / dropped" and § "11. Phase B order"; `SOURCE_MAP.md` § "M12" TODO rows: Config rest of keys, 12 compat stubs, JEI plugin, `ForceFarmable`, Railcraft holders, parity audit, regression sweep.
- M12 custom JEI recipe categories — `M12_FEASIBILITY.md` § "7. JEI decision": "recommend deferring them out of M12 unless requested".

---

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

## H. Unresolved Technical Questions / Assumptions / Risks

From `DartCraft-1.8.9/docs/KNOWN_ISSUES.md`: #4 (NEI/JEI), #5 (pipe backend prerequisite), #6 residual (IC2 EU, `IVisRepairable`, `IToolGrafter`, Thaum `doRepair`), #7 (shimmer residual), #8 (infuser floating tome / translucent glass / facing orientation), #9 (verdict pending on jar `DBF76D15`).

From `DartCraft-1.8.9/docs/M01_FEASIBILITY.md` — § "3. Unknowns (must close in Phase B...)": U1–U6 listed; no later document explicitly states them closed (documented as forgeSrc-verified in `PORTING_LOG.md` § "2026-09-20 — M01 B2", but the feasibility doc itself is not updated).

From `DartCraft-1.8.9/docs/M02_FEASIBILITY.md` — § "3. Unknowns": U1–U4; § "4. Risks": R1 (TESR-block recursion), R2 (missingno during transition).

From `DartCraft-1.8.9/docs/M07_FEASIBILITY.md` — § "4. Risks": "MEDIUM (one): flight-feel parity ... feel needs user airtime."; § "3. Deferred / dropped": PUNISH timer vs vanilla-enderman fallback decision.

From `DartCraft-1.8.9/docs/M09_FEASIBILITY.md` — § "3. Deferred / dropped": "U1: endertot stare-aggro/port of pumpkin check"; "U2: sheep `raw/cookedLambchop` drops ... order within B."

From `DartCraft-1.8.9/docs/M10_FEASIBILITY.md` — § "1": "RISK (one): `CreeperReflector` ... reaches creeper fuse/radius via `getDeclaredFields()[1]/[3]` — index-fragile across versions."; fallback "skip call + TODO".

From `DartCraft-1.8.9/docs/M12_FEASIBILITY.md` — § "10. Risks": "MEDIUM — scope creep"; "MEDIUM — `deobfCompile` offline resolution ... confirm an actual `build` resolves it before relying on it"; "LOW — reflection drift ... may differ across the compat mods' 1.8.9 versions". § "7. JEI decision": custom recipe categories "deferred sub-scope (decide in B)".

From `DartCraft-1.8.9/docs/PORTING_STATUS.md` — § "Where we are": "Known inert stubs: engine power output (M11/M12), drill/saw EU (M12), charge I/O (M12), forestry/IC2/Thaum branches (M12), full Config (M12 interim defaults live)."

From `DartCraft-1.8.9/docs/MILESTONES.md` — § "M11": "Risks: HIGHEST (1.5.2 code extends BC `Pipe/TileGenericPipe` directly; 1.8.9 BC7 API differs...)".

---

## I. Architecture Decisions

Sources and headings:

- Boundary-first, core compat-free — `DEVIATIONS.md` #4 ("Core has zero hard compat imports; IC2/TE checks live in `compat/`"); `M12_FEASIBILITY.md` § "4. Design decisions" item 4.
- Registry names replace numeric block/item IDs — `M04_FEASIBILITY.md` § "3" ("Planned format modernization ... stores registry-name strings"); `M12_FEASIBILITY.md` § "2.1".
- Old Forge liquids → Forge Fluids; tanks → `FluidTank` — `M08_FEASIBILITY.md` § "2. Compat-decoupling design" ("Tanks → Forge Fluids").
- Power → internal float store with a BC adapter only when BC present — `M08_FEASIBILITY.md` § "2" ("Power → internal store"); `M12_FEASIBILITY.md` § "6. Power boundary".
- Networking: 15 classes on `SimpleNetworkWrapper`, fresh discriminators 0–14, 1.5.2 numeric IDs carried as payload — `M03_FEASIBILITY.md` § "3. Message design".
- `registerTESRItemStack` rejected; TileBox via `ItemMeshDefinition`; chest-family via dummy-TE TEISR — `M02_FEASIBILITY.md` § "2"; `DEVIATIONS.md` #2 and #11.
- Machine render: engine = TESR; infuser/frame = static multi-element baked models — `DEVIATIONS.md` #18.
- GUI side-tabs = Thermal Expansion 1.8.9 CoFH framework copied under `bluedart.*` — `DEVIATIONS.md` #22.
- Bricks/slabs/stairs removed outright — `DEVIATIONS.md` #17.
- Slab/stairs as 17 vanilla TE-less blocks, not a TE color bridge — `DEVIATIONS.md` #14.
- Ore glow as baked fullbright overlay (no TESR) — `DEVIATIONS.md` #15.
- Same-color slabs merge into double slabs — `DEVIATIONS.md` #16.
- Infuser collision footprint = full cell — `DEVIATIONS.md` #20.
- Machine item models named after block registry names — `DEVIATIONS.md` #21.
- Wrench dismantle drops meta 0 — `DEVIATIONS.md` #12.
- Pickup delay 10 ticks (not 1.5.2's 40) — `DEVIATIONS.md` #7.
- `PacketHandler.java:100` fallthrough fixed — `DEVIATIONS.md` #5.
- `compat/` present-but-mostly-disabled via `CompatModules.init()` in `postInit` — `M12_FEASIBILITY.md` § "4. Design decisions" item 3.

---

## J. Testing Procedures and Results

Procedure:
- `TESTING.md` — § "TESTING.md — DartCraft 1.8.9 port": "Protocol (binding): Survival unless stated. One checklist per milestone. Never mark VERIFIED without evidence (log lines, screenshots, or user verdict quoted)."
- `MILESTONES.md` — workflow line: "E-user test → F-polish. Smoke `runServer` max TWICE per milestone. No advance, no `milestone` commit without explicit user approval."
- `HANDOFF.md` — "§ 3. Rules for the next agent" item 5: "NEVER copy `build/libs` to Prism after `runServer`"; item 7: "ALWAYS `clean build` ... confirm with `jar tf`".
- `HANDOFF.md` — "§ 2": "Machine/texture diagnosis: read the INSTANCE's `logs/fml-client-latest.log` ... search `TEXTURE ERRORS`, `Model definition for location`, `broken aspect ratio`."

Results as documented (with quoted status):
- M01 — `TESTING.md` § "M01 — Bootstrap & wrench slice" / "### B2 ... — PASS (user: "it fixed now", "perfect")".
- M02 — `TESTING.md` § "M02 — Item models, TileBox render, sounds (jar `7F4FFBBD`) — PASS".
- M03 — `TESTING.md` § "M03 — Networking (jar `BD111461`) — AWAITING user retest"; shimmer PASS noted.
- M04 — `TESTING.md` § "M04 — Upgrade core (jar `33E2FF64`) — PASS (user: "everything behave as before")".
- M05 — `TESTING.md` § "M05 ... — AWAITING retest"; "Prior M05 build (jar `93821AF9`) — FAIL with notes".
- M06 — `TESTING.md` § "M06 ... — AWAITING user test"; hand-pose + crash fix marked `[x]`.
- M07 — `TESTING.md` § "M07 ... — AWAITING user test"; "Server smoke 1 of 2 (M07) PASS".
- M08+M09+M10 — `TESTING.md` § "M08+M09+M10 — batch (jar `94A19B6E`) — AWAITING user test"; server smoke PASS.
- M08 render cycle — `TESTING.md` § "### M08 machine render cycle (jar `28D3CF27` → `DBF76D15` → `B559D672` → `0AAC9E5D` 2026-11-30) — AWAITING user verdict".
- M12 Phase A/B smokes — `PORTING_LOG.md` § "2026-12-03 - M12 Phase B (first slice)" and § "2026-12-03 - M12 Phase B: BuildCraft MJ power": "smoke PASS" (BC-present 10 mods and no-BC 4 mods).
- Smoke budget — `PORTING_STATUS.md` § "What has been tested": "Smoke budget: M01 1/2, M03 1/2, M06-fix 1 (crash), M07 1/2, batch 1, 2026-10-04 machine-fix cycle 6 (one per round)."

Note: no test artifact (log file, screenshot, console dump) is stored in the repo; results are prose/quote-level only.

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

## L. Duplicate Information

- M08 machine-render saga appears in: `PORTING_STATUS.md` § "Where we are" + § "What has been tested" + § "Key discoveries"; `HANDOFF.md` § "1"; `PORTING_LOG.md` (multiple dated entries 2026-10-04, 2026-11-30); `TESTING.md` § "### M08 machine render cycle"; `KNOWN_ISSUES.md` #8; `DEVIATIONS.md` #18/#19/#21; `M08_FEASIBILITY.md` § "2" (three UPDATE notes).
- Deploy-path change repeated in: `PORTING_STATUS.md` § "Where we are"; `HANDOFF.md` § "1" and "§ 2"; `MILESTONES.md` workflow line; `PORTING_LOG.md` § "2026-11-30 - deploy path change".
- Machine item-model rename (C15 / #21) repeated in `KNOWN_ISSUES.md` C15, `SOURCE_MAP.md` § "M08", `DEVIATIONS.md` #21, `M08_FEASIBILITY.md` § "3" U3, `PORTING_LOG.md` issues #1-#5.
- M11 pipe deferral repeated in `MILESTONES.md` § "M11", `KNOWN_ISSUES.md` #5, `M11_FEASIBILITY.md`, `SOURCE_MAP.md` § "M11", `M12_FEASIBILITY.md` § "1"/§ "5"/§ "8".
- M12 Phase A/B status repeated in `PORTING_STATUS.md`, `HANDOFF.md` § "1", `SOURCE_MAP.md` § "M12", `M12_FEASIBILITY.md` update, `PORTING_LOG.md` two 2026-12-03 entries.
- 1.8.9 API name-change list repeated in `PORTING_STATUS.md` § "Key discoveries" and `PORTING_LOG.md` (M05/M06/M07 entries) and `SOURCE_MAP.md` rows.
- Reading-order instructions repeated in `PORTING_STATUS.md` § "FRESH AGENTS: reading order" and `HANDOFF.md` § "1" (last paragraph).
- Deployment/toolchain block repeated in `HANDOFF.md` § "2" and `MILESTONES.md` workflow line.
- M05 brick/slab/stair removal repeated in `DEVIATIONS.md` #17, `SOURCE_MAP.md` § "M05", `KNOWN_ISSUES.md` C9/C10, `M05_FEASIBILITY.md` § "1", `PORTING_STATUS.md` § "Where we are".
- GUI-tab rewrite repeated in `DEVIATIONS.md` #22, `KNOWN_ISSUES.md` C13, `SOURCE_MAP.md` § "M08", `PORTING_LOG.md` § "2026-12-03 - GUI tabs rewritten", `TESTING.md` § "### M08 machine render cycle".
- Note: `M09_FEASIBILITY.md` § "3" contains the garbled token "§3 decision Hacienda" — likely a duplicated/corrupted fragment; no matching text found elsewhere.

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

## P. Contradictory Statements (both quotes; NOT resolved)

1. M01 feasibility document exists vs "M01 has none".
   - `HANDOFF.md` § "§ 2. Repository layout & toolchain": "`MILESTONES.md` (12), `M02–M12_FEASIBILITY.md` (M01 has none — predates the pattern)".
   - `PORTING_LOG.md` § "2026-09-20 — M01 Phase A (commit `fc1747a`, no code)": "`docs/M01_FEASIBILITY.md`: wrench-slice inventory ..."; file exists at `DartCraft-1.8.9/docs/M01_FEASIBILITY.md`.

2. M01 commit status: pending vs committed.
   - `SOURCE_MAP.md` § "M01 — bootstrap & wrench (DONE code, test PASS, commit pending)".
   - `MILESTONES.md` § "M01 — Bootstrap & wrench slice [DONE, `milestone 01` committed]".

3. M02 commit status: pending vs committed.
   - `SOURCE_MAP.md` § "M02 — models, TileBox render, sounds (DONE code, tests PASS, commit pending)".
   - `MILESTONES.md` § "M02 — Item models, TileBox renderer, sounds baseline [DONE, `milestone 02` committed]".

4. M03 status: in progress vs committed.
   - `SOURCE_MAP.md` § "M03 — Networking (IN PROGRESS, user retest pending)".
   - `MILESTONES.md` § "M03 — Networking [DONE, `milestone 03` committed]".

5. "M01–M07 DONE" vs pending tests, within/around the same doc set.
   - `PORTING_STATUS.md` § "Where we are": "M01–M07: DONE".
   - `TESTING.md` § "M03 ... — AWAITING user retest"; § "M05 ... — AWAITING retest"; § "M06 ... — AWAITING user test"; § "M07 ... — AWAITING user test".

6. Infuser "push": "no bug found" vs re-opened and fixed.
   - `PORTING_LOG.md` § "2026-10-04 - M08 infuser leg/z-fight fix": "Push report (no bug found, all parity-verified) ... no pusher exists anywhere in the port."
   - `KNOWN_ISSUES.md` § "## Open" #9: "re-opened 2026-11-30, QoL deviation applied ... FIX: full-cell footprint `0,0,0 → 1,0.7,1`".

7. BC availability: absent vs present.
   - `M11_FEASIBILITY.md` § "2. Environment evidence (no guessing)": "search of ... ZERO hits. No BC API to compile against".
   - `M12_FEASIBILITY.md` § "1" UPDATE: "The user ported **BuildCraft 3.7.4 → 1.8.9** ... DartCraft now compiles against it (`provided` dep)". (The M11 doc carries its own "verdict SUPERSEDED" note; both statements remain in the files.)

8. M12 environment table BC cell: no vs superseded.
   - `M12_FEASIBILITY.md` § "1" table: "| **BuildCraft** | no (M11 already cache-searched: zero) | no | pipes stay deferred (M11 verdict) |".
   - `M12_FEASIBILITY.md` § "1" UPDATE: "This supersedes the "BC absent" rows in §1 for BuildCraft".

9. M05 milestone marker: none vs committed.
   - `PORTING_LOG.md` § "2026-09-28 — M05 close-out (session wrap, NO `milestone 05` marker)": "Next session: those two verdicts → `milestone 05` (needs explicit user approval like before)".
   - `PORTING_STATUS.md` § "Where we are": "M01–M07: DONE, `milestone 05` (`2c0c3af`), `milestone 06` (`dec5d7d`, provisional ...) committed."

10. Machine animation: U/recommend static vs TESR done.
    - `M08_FEASIBILITY.md` § "2" (original text): "Machine renders: baked static models first ... piston/lid animation via TESR is a U (recommendation: static now, animation in polish — see §4)."
    - `DEVIATIONS.md` #18: "Machine renders: **engine = TESR** ... the piston/trunk animation and the active/inactive trunk skin swap work." (M08 doc carries an UPDATE note to this effect.)

11. Section vs label in KNOWN_ISSUES.
    - `KNOWN_ISSUES.md` § "## Open" lists item "3. (VERIFIED) Chest-box render chain" and item "9. (VERIFIED, not a 1.5.2 bug — re-opened 2026-11-30, QoL deviation applied)".
    - `PORTING_STATUS.md` § "Known problems / blockers": "KNOWN_ISSUES C1–C10 closed; #3 VERIFIED (chest chain); #5 DECIDED".

12. Status-header date vs content.
    - `PORTING_STATUS.md` § "## Where we are (2026-10-04, ...)" while the same section and later sections describe 2026-11-30 and 2026-12-03 events ("2026-12-03: the GUI side-tabs were rewritten ..."; "M12 Phase B started 2026-12-03").

13. M08–M10 milestone status: committed vs no markers.
    - `MILESTONES.md` § "M08"/"M09"/"M10" carry no "[DONE ... committed]" status.
    - `PORTING_STATUS.md` § "Where we are": "M08+M09+M10: `port:` (`a5c51a3` ...) + `docs:` (`d70a844`) committed. NO `milestone` markers".

---

## Q. Outdated / Deprecated Docs

- `DartCraft-1.8.9/docs/PORTING_STATUS.md` § "## Where we are" header date "(2026-10-04, ...)" is stale relative to its own 2026-11-30/2026-12-03 content.
- `DartCraft-1.8.9/docs/M11_FEASIBILITY.md` § "2. Environment evidence" ("ZERO hits. No BC API to compile against") is explicitly marked "verdict SUPERSEDED" in the same file's 2026-12-03 UPDATE block.
- `DartCraft-1.8.9/docs/M12_FEASIBILITY.md` § "1" BuildCraft row / § "5. Per-module verdict" item 5 ("BuildCraft — none") are superseded by the same file's 2026-12-03 UPDATE.
- `DartCraft-1.8.9/docs/M08_FEASIBILITY.md` § "2" ("baked static models first") and § "4" ("static-first recommendation") are superseded by its own "UPDATE 2026-11-30 (engine)" note and by `DEVIATIONS.md` #18.
- `DartCraft-1.8.9/docs/SOURCE_MAP.md` § "M01" and "§ M02" headers ("commit pending") and § "M03"/"§ M04" headers ("IN PROGRESS") are outdated vs `MILESTONES.md` commit statuses.
- `DartCraft-1.8.9/docs/SOURCE_MAP.md` § "M11 — Transport pipes (UNBLOCKED 2026-12-03 ...)" already supersedes the M11 deferral, while `KNOWN_ISSUES.md` #5 still reads "DEFER, no code" with "M12 prerequisite: a BC7 1.8.9 API jar".
- `DartCraft-1.8.9/docs/M02_FEASIBILITY.md` § "3. Unknowns" U2 ("`net.minecraft.util.SoundEvent` absent in 2318") is contradicted by later sound work in `PORTING_LOG.md` § "2026-09-20 — M02 B1+B2" (sounds fixed and user-verified).
- `DartCraft-1.8.9/docs/M01_FEASIBILITY.md` § "3. Unknowns (must close in Phase B...)" U1–U6 are not marked closed in-file (closure is only implied by later log entries).
- `DartCraft-1.8.9/docs/PORTING_LOG.md` historical entries name the old deploy path; the doc itself notes this in § "2026-11-30 - deploy path change": "Historical entries above still name the old path; they record what was true then."
- `DartCraft-1.8.9/docs/TESTING.md` § "M03" and § "Prior M05 build" contain unchecked plans that are superseded by later builds (e.g. "M03 ... AWAITING user retest").

---

## Data-quality notes (typos / corruption observed, no action taken)

- `M09_FEASIBILITY.md` § "3": "M07 feasibility §3 decision Hacienda" (garbled token).
- `M08_FEASIBILITY.md` § "4": "fluid re-homing (untestedutterritory ...)" (corrupted word).
- `KNOWN_ISSUES.md` § "## Open" #9: footprint quoted inconsistently ("0.1/0.0/0.1 → 0.9/0.7/0.9" versus the fix line "`0,0,0 → 1,0.7,1`").
- `PORTING_STATUS.md` § "FRESH AGENTS: reading order": "transcript renders `MeshTileBox` as `SearchTileBox`" (known rendering quirk, not a file error).
