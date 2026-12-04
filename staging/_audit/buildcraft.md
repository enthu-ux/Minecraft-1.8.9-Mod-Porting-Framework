# BuildCraft Port Documentation Audit

Audit scope: the BuildCraft porting documentation tree under
`BuildCraft porting\` (relative to the workspace's sibling directory
`..\..\BuildCraft porting`, i.e. `C:\Users\wassi\Desktop\minecraft mods\BuildCraft porting`).
This is a READ-ONLY audit. No existing file was modified, moved, renamed or
deleted. All paths below are relative to `minecraft mods\`.

Method note: documentation claims were recorded as written. No claim was treated
as verified merely because the docs assert it; proposed/deferred work is called
out as such. Contradictions are reported, not resolved. Where a document is
silent, the entry says **NOT STATED**.

---

## A. Document Inventory Table

### A.1 Prose documentation (audited in full or by section)

| Path (relative to `minecraft mods`) | Purpose / type | Size | Notes |
| --- | --- | ---: | --- |
| `BuildCraft porting\BuildCraft-1.5.2\README.md` | Upstream source README | 488 B | BuildCraft 3.7 for 1.5.2; build instructions claim Java 11 (see K/Q). |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\FINAL_REPORT.md` | Release report | 9,047 B | Dated 2026-11-13; declares release. Predates slices 13/14. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\ASSUMPTIONS.md` | Assumption register A1–A31 | 7,906 B | Working assumptions, each marked verified or judgement call. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\PORT_PLAN.md` | Phase/slice plan | 13,720 B | Phases 0–8 plus post-release slice 13. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\STATE.md` | Authoritative status | 143,659 B | Handoff snapshot, gate status, historical slice log (to 2026-11-15). |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\HANDOFF.md` | Quick resume sheet | 42,599 B | Mirrors STATE; current state + constraints. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md` | 1.5.2→1.8.9 mapping ledger | 114,301 B | Per-slice tables + behavioral notes; "Open API Work" closure. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\FEATURE_LEDGER.md` | Feature status ledger | 82,899 B | Per-slice feature rows, backlog, module table, Phase 8, slice 13. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\TEST_MATRIX.md` | Test/evidence matrix | 94,227 B | Per-slice test rows + global non-regression + Phase 8 + slice 13. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE7_ENGINE_INVESTIGATION.md` | Slice 7 brief | 69,326 B | Engine mechanics, risks, outcome, client fixes. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE8_FACTORY_ENERGY_INVESTIGATION.md` | Slice 8 reconnaissance | 3,948 B | Tank/pump/refinery scoping. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE8B_PUMP_WORKING.md` | Slice 8b working notes | 23,877 B | Pump contract, 1.8.9 API facts, client fixes, assets. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE8C_REFINERY_WORKING.md` | Slice 8c working notes | 7,375 B | Refinery hybrid logic/render, client fix, pitfalls. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE9_TRANSPORT_INVESTIGATION.md` | Slice 9 plan | 13,016 B | Transport sub-slice plan, rendering option decision, risks. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE9C_LIQUID_PIPES_INVESTIGATION.md` | Slice 9c notes | 12,997 B | Liquid pipes, 7.2 fluid renderer migration. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE9D_POWER_PIPES_INVESTIGATION.md` | Slice 9d notes | 14,509 B | Power pipes, behavior notes, time-source bug. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE9E_GATES_INVESTIGATION.md` | Slice 9e brief | 6,817 B | Wires/gates scope, rendering, risks. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE10_SILICON_INVESTIGATION.md` | Slice 10 brief | 5,916 B | Silicon scope, core support, recipes. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE11_BUILDERS_INVESTIGATION.md` | Slice 11 brief | 9,933 B | Builders scope, dropped content, recipes. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE13_LP_HOOK_INVESTIGATION.md` | Slice 13 brief | 4,277 B | LogisticsPipes hook; status reads DEPLOYED. |
| `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE14_ADDON_PIPE_RENDER_INVESTIGATION.md` | Slice 14 brief | 3,723 B | Addon pipe sprite/full-block hook; DEPLOYED. |

### A.2 Evidence directory (`BuildCraft porting\BuildCraft-1.8.9\PORTING\evidence\`)

481 files total: 181 `*.txt`, 297 `*.log`, plus `run_server_smoke.ps1`,
`slice2_power_harness.java`, `slice2_wrench_harness.java`, and 52 backup
subdirectories (each with a small `README.txt`). The `*.txt` evidence files are
grouped below (prefix → purpose):

| Group (prefix) | Count | Purpose |
| --- | ---: | --- |
| `run_server_*` (`.console.log`, `.latest.log`) | ~298 | Dedicated-server smoke logs (per slice/fix). |
| `build_artifact_*`, `build_*` | ~30 | Offline-build / reobf artifact records. |
| `deployment_*` | 27 | Prism deployment hash-match records. |
| `slice7_*` | 21 | Engine commands, javap dumps, explosion/fuel/tick probes. |
| `slice12_*` | 10 | Factory smoke summaries and fixes. |
| `slice2_*` | 9 | Wrench harness/source/API verification. |
| `tank_*` | 8 | Tank comparator/smoke/reload commands. |
| `slice6_*`, `slice5_*` | 8 / 7 | Laser/renderer `javap` + client verifications. |
| `pump_*` | 8 | Pump diag/engine/realpath/frozentime probes. |
| `slice10_*`, `slice11_*` | 6 / 5 | Silicon and Builders closures/models. |
| `slice9f_*`, `slice9gh_*`, `slice9d_*`, `slice9c_*`, `slice9b_*`, `slice9a_*`, `slice9e_*` | 6/4/3/1/1/1/1 | Transport sub-slice smoke summaries and closures. |
| `phase8_*` | 4 | Integration audit + regression summary/commands. |
| others | — | `slice8a/8b/8c`, `slice3/4`, `liquid_*`, `power_*`, `comparator_*`, `client_*`, `reobf`, `gate`, `pipe`, `refinery`, `asset`, `wrench` (1–2 each). |

The backup subdirectories are named `deployed_*_backup\` (52 total), e.g.
`deployed_phase8_pre_backup\`, `deployed_slice9d_final_backup\`; each contains a
`README.txt` recording the backed-up jar's size/SHA256.

### A.3 Reference directory

`BuildCraft porting\reference\forge-1.8.9\` — a Forge 1.8.9 source tree only.
**No documentation files** (`*.md`, `*.txt`, `*.properties`) were found (0
matches). Lists only `.java` sources under `net\minecraftforge\...` and
`paulscode\...`. This is the port's local API authority (see `ASSUMPTIONS.md`
A2).

### A.4 Noise — explicitly excluded from the audit

| Noise class | Examples (paths relative to `minecraft mods`) | Reason |
| --- | --- | --- |
| Licenses | `BuildCraft porting\BuildCraft-1.5.2\buildcraft_resources\LICENSE.txt`; `BuildCraft-1.8.9\src\main\resources\LICENSE.txt`; `BuildCraft-1.8.9\build\resources\main\LICENSE.txt` | License text, not port docs. |
| Upstream Forge changelogs | `BuildCraft-1.8.9\build\tmp\retromapReplacedMain\rangelog*.txt` (~100 files) | Build-tool generated changelogs. |
| Texture placeholders | `BuildCraft-1.5.2\buildcraft_resources\mods\buildcraft\textures\items\fuel.txt`; `...\textures\blocks\oil.txt`; `...\oil_flow.txt` | Animation frame metadata, not prose. |
| Java / Gradle sources | `BuildCraft-1.5.2\build.gradle`, `gradlew*`, `.classpath`, `.project`, `reference\forge-1.8.9\**\*.java`, `slice2_*_harness.java` | Code, not documentation. |
| Server runtime | `BuildCraft-1.8.9\run\eula.txt` | Mojang EULA. |
| Log noise | 297 `evidence\run_server_*.log` | Per-run server logs; summarized by the `*_summary.txt` files. |

**Most-important summaries read:** `evidence\phase8_audit.txt`,
`evidence\phase8_regression_summary.txt`, `evidence\run_server_summary.txt`,
`evidence\client_crash_analysis.txt`, `evidence\asset_verification.txt`,
`evidence\slice7_server_smoke_summary.txt`, `evidence\slice8a_client_fixes.txt`,
`evidence\slice8b_client_fixes.txt`, `evidence\slice9e_gate_wire_smoke_summary.txt`,
`evidence\slice10_closure.txt`, `evidence\slice11_closure.txt`,
`evidence\slice9f_closure.txt`, `evidence\slice9gh_closure.txt`,
`evidence\slice12_frame_pipe_style_summary.txt`, and the stale-plan reference
`evidence\deployed_slice9d_final_backup\README.txt`.

---

## B. Mod Facts

| Fact | Value | Evidence (exact quote + file + heading) |
| --- | --- | --- |
| Mod name | BuildCraft (BuildCraft 3.7.4) | `FINAL_REPORT.md` "1. Summary": "A behavior port of BuildCraft 3.7.4 ..." |
| Original MC version | Minecraft 1.5.2 | `FINAL_REPORT.md` "1. Summary": "from Minecraft 1.5.2 / Forge 7.8.1.738" |
| Original Forge | Forge 7.8.1.738 | `FINAL_REPORT.md` "1. Summary" |
| Target MC version | Minecraft 1.8.9 | `FINAL_REPORT.md` "1. Summary": "to Minecraft 1.8.9 / Forge 11.15.1.2318" |
| Target Forge | 1.8.9-11.15.1.2318 | `STATE.md` "Environment": "Forge \| 1.8.9-11.15.1.2318-1.8.9" |
| Upstream source version | BuildCraft 3.7.4 (`BuildCraft-1.5.2\`) | `PORT_PLAN.md` Phase 0: "Read-only source inventory (464 Java files)."; `STATE.md` "Objective" |
| Render-migration authority | BuildCraft 7.2.x / 7.2.8 (1.8.9) | `FINAL_REPORT.md` "5. Deviations" item 7: "Marker rendering migrated from BuildCraft 7.2.x."; `SLICE8C_REFINERY_WORKING.md` "Source split (user decision)": "Render + GUI: BuildCraft 7.2.8 (MC 1.8.9) at `C:\Users\wassi\Desktop\BuildCraft-7.2.x`" |
| Source tree policy | Read-only | `STATE.md` "Objective": "Source tree is read-only: `..\..\BuildCraft-1.5.2`." |

### Port status — exact quotes

1. `FINAL_REPORT.md` (top matter): "Status: RELEASED. Phase 8 (Integration and
   Release) is CLOSED / CLIENT-VERIFIED (user, 2026-11-13, "close phase 8").
   Every port slice is CLOSED / CLIENT-VERIFIED ... and the release is signed
   off."
2. `FINAL_REPORT.md` "6. Intentionally dropped": "No other 1.5.2 feature is
   dropped."
3. `STATE.md` "Next Move": "**None - the port is complete and RELEASED.** Phase 8
   (Integration and Release) is CLOSED / CLIENT-VERIFIED ... and every slice
   (1-12) is CLOSED / CLIENT-VERIFIED."
4. `STATE.md` "Handoff Snapshot (2026-11-13)": "**Open (in progress):** slice 13,
   the LogisticsPipes integration hook."
5. `STATE.md` "Slice 13 deployed with LogisticsPipes (2026-11-15)": artifact
   1,079,793 bytes, SHA256 `51D1009B...`, "superseding the Phase 8 jar".
6. `STATE.md` "Slice 14 deployed with LogisticsPipes (2026-11-15)": artifact
   1,080,438 bytes, SHA256 `F17D08D6...`, "superseding the slice-13 jar".
7. `SLICE13_LP_HOOK_INVESTIGATION.md` top: "Status: **DEPLOYED** (2026-11-15)."
8. `SLICE14_ADDON_PIPE_RENDER_INVESTIGATION.md` top: "Status: **DEPLOYED**
   (2026-11-15)."
9. `PORT_PLAN.md` "Post-release - LogisticsPipes integration hook (OPEN)":
   "Opened 2026-11-13 ... Source landed; build + boundary smoke pass; deploy +
   client test held until LogisticsPipes Phase E."
10. `FEATURE_LEDGER.md` "Module Backlog" (Transport row): "9g/9h are BLOCKED on
    Silicon/Builders." (Contradicts item 5/closures — see P.)

Artifact of record per `FINAL_REPORT.md` "7. Artifact and deployment":
`build/libs/buildcraft-1.8.9-3.7.4.jar`, 1,079,340 bytes, SHA256
`9E3DA0A488362A32C357BFD46185F60754B345FFCDB2B00463B78FA4323CADC5`. The
post-Phase-8 slices supersede it (`STATE.md` 2026-11-15 entries).

---

## C. Implemented Subsystems (slices)

Status legend as written in the docs (not independently verified). Source:
`PORT_PLAN.md`, `STATE.md` "Gate Status", `TEST_MATRIX.md`, `FEATURE_LEDGER.md`.

| Slice | Subsystem | Status (doc claim) |
| --- | --- | --- |
| 1 | Core foundation & items (wrench, 5 gears, creative tab, recipes, localization) | CLOSED / accepted 2026-10-25 |
| 2 | Core API & power foundations, `/buildcraft` command | CLOSED / accepted 2026-10-25 |
| 3 | Fluid/oil/spring world-generation foundations | CLOSED / accepted 2026-10-26 |
| 4 | Networking foundations (packet body, transport adapter, `ClassMapping`) | CLOSED / accepted 2026-10-26 |
| 5 | Core entities (lasers) + client tick handler | CLOSED / accepted 2026-10-26 |
| 6 | Rendering foundations (laser renderers, icon provider, texture stitch) | CLOSED / accepted 2026-10-26 |
| 7 | Energy engines (redstone/stirling/combustion), fuel/coolant, TESR, GUIs | CLOSED / client-verified after fixes 1–4 |
| 8a/8b/8c | Tank / Pump / Refinery | CLOSED / client-verified |
| 9a–9d | Transport framework + item pipes / remaining item pipes / liquid pipes / power pipes | CLOSED / client-verified |
| 9e | Wires + gates + gate GUI | CLOSED 2026-11-10 |
| 9f | Plugs + cobblestone structure pipes | CLOSED / client-verified 2026-11-11 |
| 9g/9h | Transport triggers/actions + assembly recipes; transport blueprints | COMPLETE at faithful-port scope 2026-11-11 |
| 10 | Silicon (lasers + assembly table) | CLOSED / client-verified 2026-11-11 |
| 11 | Builders (Filler, Markers, Template) | CLOSED / client-verified 2026-11-12 |
| 12 | Factory (Quarry, Mining Well, Plain Pipe, Hopper, Auto Workbench, Frame) + Phase 3 leftovers | CLOSED / client-verified 2026-11-13 |
| 13 | LogisticsPipes receive-filter hook (`IPipeReceiveFilter`) | DEPLOYED 2026-11-15 (`SLICE13...`); still OPEN in `TEST_MATRIX.md`/`PORT_PLAN.md` |
| 14 | Addon pipe sprite provider + full-block pipe hook (`IFullBlockPipe`) | DEPLOYED 2026-11-15 |

Six `@Mod` modules: `BuildCraft|Core`, `|Energy`, `|Transport`, `|Builders`,
`|Silicon`, `|Factory` (`FINAL_REPORT.md` "2. Scope", table).

Deviations/adaptation tactics recorded (not subsystems per se):
`1.5.2 logic + 1.8.9/7.2 renderer` hybrid for tank/refinery/liquid pipes
(`SLICE8C_REFINERY_WORKING.md` "Source split"; `SLICE9C...` "7.2 fluid renderer
migration"), and `1.5.2 renderer re-ported` for the frame/chute
(`SLICE12_frame_pipe_style_summary.txt`).

---

## D. Completed Milestones

- Phase 0 — Scaffold and Documentation: all five checkboxes `[x]` (`PORT_PLAN.md` Phase 0).
- Phase 1 — Core Foundation and Items: accepted 2026-10-25 (`PORT_PLAN.md`).
- Phase 2 — Core Systems (slices 2–6): accepted 2026-10-25/26 (`PORT_PLAN.md`).
- Phase 3 — Energy: slices 7/8a–8c complete; leftovers closed in 9g/9h and 12 (`PORT_PLAN.md`).
- Phase 4 — Transport: 9a–9h all `[x]` (`PORT_PLAN.md`).
- Phase 5 — Factory: slice 12 `[x]`; dead Builder/Architect/Library `[ ]` dropped (`PORT_PLAN.md`).
- Phase 6 — Builders: slice 11 `[x]` (`PORT_PLAN.md`).
- Phase 7 — Silicon: slice 10 `[x]` (`PORT_PLAN.md`).
- Phase 8 — Integration and Release: CLOSED (`PORT_PLAN.md` §"Phase 8"; `FINAL_REPORT.md`; `TEST_MATRIX.md` "Phase 8"): static audits PASS, regression smoke PASS, final report written, user client regression PASS 2026-11-13.
- Post-release slices 13 and 14: source landed, built, smoked, artifact-verified, deployed (`STATE.md` 2026-11-15 sections).

Milestone hashes of record (`STATE.md` "Gate Status" and `FINAL_REPORT.md`):
release `9E3DA0A4...` (1,079,340 B); slice 12 client-verified `8BE057EA...`
(1,079,210 B); slice 13 `51D1009B...` (1,079,793 B); slice 14 `F17D08D6...`
(1,080,438 B).

---

## E. Remaining / Incomplete Milestones

- **Slice 13 (LogisticsPipes integration hook):** reported DEPLOYED on
  2026-11-15 (`SLICE13_LP_HOOK_INVESTIGATION.md`; `STATE.md`) but still labelled
  OPEN with `S13-D1` Deployment = **DEFERRED** and `S13-C1` Client test =
  **DEFERRED** in `TEST_MATRIX.md` "## Slice 13 - LogisticsPipes integration hook
  (OPEN)". A later `STATE.md` entry says it was deployed alongside LP, so these
  rows are stale (see P/Q).
- **Slice 14:** `SLICE14...` reports DEPLOYED; no `TEST_MATRIX.md` rows exist for
  slice 14 at all — **NOT STATED** in the test matrix.
- **Documentation closure after slice 13/14:** `FINAL_REPORT.md`, `HANDOFF.md`,
  `API_DELTA.md` "Open API Work", and `FEATURE_LEDGER.md` were not updated to
  cover slices 13/14 (see Q). `HANDOFF.md` "Hard constraints"/"Key documents"
  still frame slice 13 as the only open item.
- **Remaining known delta (accepted, not fixed):** 1.5.2's drop filter for
  `LogisticsBlockGenericPipe` (`getDrops` refuses automated removal) is not
  restored — `SLICE14_ADDON_PIPE_RENDER_INVESTIGATION.md` "Known remaining delta
  (documented, not fixed)".
- **Automated client regression:** none — "Client visuals are verified by the
  user, not by an automated `runClient` (prohibited)." (`FINAL_REPORT.md`
  "8. Known issues").
- `FEATURE_LEDGER.md` "Module Backlog" lists Core/API/Energy/Transport/Factory
  as IN PROGRESS (stale vs closures — see P).

---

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

## H. Unresolved Technical Questions / Assumptions / Risks

### H.1 Assumptions register (`ASSUMPTIONS.md`, A1–A31)

Each is marked verified or a judgement call. Notable open/judgement items:

- **A1** License MMPL 1.0.1 authoritative; "Some file headers contradict it."
- **A2** "No API is guessed." (basis: port instructions) — a stated policy, not a
  verified fact.
- **A5** Camel-case registry names accepted by 1.8.9 registries; basis cites
  DartCraft precedent.
- **A16** "A failed client-side check cannot be distinguished from an untested
  feature; the ledger remains `UNVERIFIED` until the user reports."
- **A21** `getPacketFrom` reuse safety (basis: Forge internals).
- **A30** `GlStateManager` equivalence to raw `GL11`.
- **A31** `RenderEnergyLaser.displayStage` advances per render pass, not tick.

### H.2 Recorded risks / open questions

- `SLICE7_ENGINE_INVESTIGATION.md` "12. Risks and Open Questions" (14 items,
  e.g. fuel still/flow art derivation, nested engine sync timing, `EnumFacing`
  null before first sync, legacy fluid NBT approximation, GUI fluid buffering).
- `SLICE9_TRANSPORT_INVESTIGATION.md` "Risks / open questions" (pipe identity
  across restarts, wooden source state, TESR performance, item rendering).
- `SLICE9E_GATES_INVESTIGATION.md` "Risks" (wire/gate rendering highest risk,
  gate GUI, item subtypes).
- `SLICE9D_POWER_PIPES_INVESTIGATION.md` "Risks / decided adaptations".
- `STATE.md` "Known Constraints / Open Risks" (runClient forbidden,
  reobfuscation caveat, `runServer` artifact overwrite).
- `SLICE8B_PUMP_WORKING.md` records the **chunk-unload rule** as a design
  requirement and a pump `tubeY` persistence deviation
  (`FINAL_REPORT.md` deviation 10).

---

## I. Architecture Decisions

- **Behaviour port, not a rewrite**; preserve architecture/mechanics/balance/NBT
  and make the smallest 1.8.9 adaptation. `FINAL_REPORT.md` "1. Summary";
  `STATE.md` "Objective".
- **Slice-gated process**: each slice compiles offline, passes a start/end
  `runServer` smoke, produces a `reobfJar`, and stops for user client testing.
  `PORT_PLAN.md` intro; `HANDOFF.md` "Hard constraints".
- **Static pipe geometry as a baked `ISmartBlockModel`** (option A) driven by an
  unlisted `PipeData` property; TESR only for dynamic contents.
  `SLICE9_TRANSPORT_INVESTIGATION.md` "Rendering".
- **Single `SimpleNetworkWrapper` channel** (discriminator 0) replacing
  per-module `@NetworkMod`; payload fanned out to every `IPacketHandler` in
  `try/catch Throwable`. `ASSUMPTIONS.md` A18–A19; `API_DELTA.md` slice 4.
- **MJ power framework retained** (BuildCraft `IPowerReceptor`/`IPowerProvider`),
  not 1.8.9 RF/Forge Energy. `SLICE9D...` "Risks"; `API_DELTA.md` slice 7 note 8.
- **Hybrid renderer policy**: 1.5.2 logic/MJ with 1.8/7.2 GUI+renderer for
  tank/refinery/liquid pipes; user-decided. `SLICE8C_REFINERY_WORKING.md`
  "Source split"; `STATE.md` Next Move item 2.
- **Module-graph deviation**: `BuildCraft|Builders` requires
  `BuildCraft|Factory` because `TileFiller extends factory.TileMachine`.
  `FINAL_REPORT.md` deviation 9; `SLICE11...` "1.8.9 adaptations" §7.
- **Deliberate drops**: facades, dead Builders "consumer" content, pollution.
  `FINAL_REPORT.md` "6. Intentionally dropped".
- **Language delivery via BuildCraft `Localization`** retained (custom path).
  `API_DELTA.md` slice 1 row 35.

---

## J. Testing Procedures and Results

**Procedure** (`FINAL_REPORT.md` "3. Method"; `PORT_PLAN.md` intro):
reconnaissance + ledger/API-delta rows → implementation → offline
`gradlew build --offline` → start/end `runServer` smoke → `reobfJar` → jar
verification (size, SHA256, `javap`, asset listing) → deployment to Prism →
user client test. Client-only fixes were deployed without a server smoke; a fix
that could affect the server was re-smoked. `runServer`/`runClient`/
`setupDecompWorkspace`/`gradlew clean` are forbidden or restricted
(`HANDOFF.md` "Hard constraints").

**Results (doc claims):**

- Every slice compiled offline; SRG spot-checked with `javap`
  (`FINAL_REPORT.md` "4. Verification").
- Server smokes report `Done`, `SawError false`, exit 0
  (`evidence/phase8_regression_summary.txt`).
- Phase 8 static audits PASS: config, language (one defect fixed — duplicate lang
  keys), registry/recipes, NBT. `evidence/phase8_audit.txt`.
- Phase 8 regression smoke PASS: 49 blocks placed, both `testforblock`
  assertions found, 19 tiles read back after restart.
  `evidence/phase8_regression_summary.txt`.
- Global non-regression G1–G10 PASS (`TEST_MATRIX.md` "Global Non-Regression").
- Client tests are user-supplied; each slice is "CLOSED / CLIENT-VERIFIED" per a
  dated user quote (`STATE.md` "Gate Status").
- Harness gotchas recorded: `/setblock`/`/fill` only in loaded chunks; spawn
  `-549,4,-803`; `/setblock` rejects quoted/bracketed NBT keys; `/testforblock`
  needs a metadata value before a tag. (`evidence/phase8_regression_summary.txt`;
  `evidence/slice9e_gate_wire_smoke_summary.txt` "Notes / harness gotchas";
  `API_DELTA.md` slice 9f note 1.)

**Not independently verified in this audit:** the smoke logs and user tests were
not re-run; results are quoted from the documents.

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

## L. Duplicate Information

- `STATE.md` "Handoff Snapshot", "Next Move", and `HANDOFF.md` "Current state"
  restate the same slice/phase status and artifact hashes
  (`HANDOFF.md` even says "its 'Handoff Snapshot' and 'Next Move' sections mirror
  this page").
- Per-slice status is repeated across `STATE.md` "Gate Status", `TEST_MATRIX.md`,
  `FEATURE_LEDGER.md`, `API_DELTA.md`, `PORT_PLAN.md`, the `SLICE*` briefs, and
  the `evidence\*_closure.txt`/`*_summary.txt` files with identical quotes and
  hashes (e.g. slice 12 artifact `8BE057EA...` appears in at least
  `FINAL_REPORT.md`, `STATE.md`, `HANDOFF.md`, `FEATURE_LEDGER.md`,
  `TEST_MATRIX.md`).
- The Phase 8 narrative is duplicated in `FINAL_REPORT.md` "4. Verification",
  `STATE.md` "Handoff Snapshot", `PORT_PLAN.md` "Phase 8", `API_DELTA.md`
  "Phase 8 mappings", `FEATURE_LEDGER.md` "Phase 8", `TEST_MATRIX.md` "Phase 8",
  and `evidence/phase8_audit.txt` / `phase8_regression_summary.txt`.
- `evidence/deployed_*_backup/*.README.txt` files duplicate hashes already in
  `STATE.md`.
- The `run_server_summary.txt` and the many `run_server_*.log` files duplicate
  the `Done (...)`/`SawError` results summarized in the matrix.
- Slice 9 sub-slice plans appear in both `SLICE9_TRANSPORT_INVESTIGATION.md`
  "Sub-slice plan" and `PORT_PLAN.md` Phase 4.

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

## P. Contradictory Statements

Contradictions are listed below and intentionally **not resolved**.

1. **"Port complete" vs "slice 13 open".**
   - `STATE.md` "Next Move": "**None - the port is complete and RELEASED.** ...
     every slice (1-12) is CLOSED / CLIENT-VERIFIED."
   - `STATE.md` "Handoff Snapshot (2026-11-13)": "**Open (in progress):** slice
     13, the LogisticsPipes integration hook."
   Both appear in the same file.

2. **Release signed off vs reopened release.**
   - `FINAL_REPORT.md` top matter: "Status: RELEASED ... and the release is
     signed off."
   - `PORT_PLAN.md` "Post-release - LogisticsPipes integration hook (OPEN)":
     "the Phase 8 artifact is superseded and must be re-verified and redeployed";
     `SLICE13...`: "reopens the closed release".
   - `STATE.md` (2026-11-15): slice 13 "superseding the Phase 8 jar", slice 14
     "superseding the slice-13 jar."

3. **Slice 13 status.**
   - `TEST_MATRIX.md` "## Slice 13 - LogisticsPipes integration hook (OPEN)":
     `S13-D1` Deployment = "DEFERRED", `S13-C1` Client test = "DEFERRED".
   - `SLICE13_LP_HOOK_INVESTIGATION.md` top: "Status: **DEPLOYED** (2026-11-15)."
   - `STATE.md` "Slice 13 deployed with LogisticsPipes (2026-11-15)".
   - `FEATURE_LEDGER.md` "Slice 13 - LogisticsPipes integration hook (OPEN,
     2026-11-13)".

4. **Transport 9g/9h status.**
   - `FEATURE_LEDGER.md` "Module Backlog" (Transport): "9g/9h are BLOCKED on
     Silicon/Builders."
   - `SLICE9_TRANSPORT_INVESTIGATION.md` "Sub-slice plan": 9h "(**BLOCKED** on
     the Builders blueprint framework)".
   - `STATE.md` "Gate Status": "Slices 9g/9h ... COMPLETE at the faithful-port
     scope"; `evidence/slice9gh_closure.txt`.

5. **Factory recipes / Energy / Factory status.**
   - `FEATURE_LEDGER.md` "Module Backlog": Energy "IN PROGRESS"; Factory
     "IN PROGRESS ... factory crafting recipes still deferred (tank/refinery
     portable now, pump dependency-blocked)"; Transport "IN PROGRESS".
   - `PORT_PLAN.md` Phase 3: "Factory crafting recipes ... **PORTED** in slice 12";
     Phase 8: "every slice ... CLOSED / CLIENT-VERIFIED".

6. **Blueprint providers / engine triggers.**
   - `STATE.md` (historical, "Next Move" items 6): "`BptBlockEngine`,
     `BptBlockTank`, `BptBlockRefinery`, and `TriggerEngineHeat` remain deferred
     ... The tank and refinery crafting recipes are not registered yet; the pump
     recipe is dependency-blocked."
   - `PORT_PLAN.md` Phase 3: "**PORTED** in slice 12 ... `TriggerEngineHeat` were
     already ported in slices 9e/9g-9h."

7. **API delta completeness.**
   - `STATE.md` "Gate Status": "Full 464-class API delta \| NOT STARTED - slice 1
     through slice 8a APIs are verified as they are ported."
   - `API_DELTA.md` "Open API Work - closed in Phase 8": "Every item is now
     ported, smoke-verified and client-verified."
   - `STATE.md` "Known Constraints": "The API delta is complete for every
     module".

8. **Toolchain Java version.**
   - `BuildCraft-1.5.2\README.md`: "**Ensure you're using Java version 11!**
     Java 17 doesn't support building for Java 6."
   - `STATE.md` "Environment": "JDK \| Temurin 1.8.0_492".
   (Different build contexts — the source vs the port — but the two documents
   state incompatible toolchains without reconciling them.)

9. **Slice 7 stated readiness.**
   - `SLICE7_ENGINE_INVESTIGATION.md` top: "the slice is implemented,
     server-verified, and deployed ... with the user re-test pending."
   - `PORT_PLAN.md` Phase 3 / `STATE.md`: slice 7 is "client-verified after fixes
     1-4" / CLOSED.

---

## Q. Outdated / Deprecated Docs

- `FINAL_REPORT.md`: dated 2026-11-13; does not mention slices 13/14 and states
  the release is signed off and "No other 1.5.2 feature is dropped" — superseded
  by the 2026-11-15 `STATE.md` entries and `SLICE14...` known delta.
- `PORT_PLAN.md` "Post-release - LogisticsPipes integration hook (OPEN)":
  describes slice 13 as open with deploy/client test held; superseded —
  `STATE.md`/`SLICE13...` report it deployed.
- `TEST_MATRIX.md` "## Slice 13 ... (OPEN)" rows (`S13-D1`, `S13-C1` DEFERRED):
  superseded by the deployment; and no slice-14 rows exist.
- `FEATURE_LEDGER.md` "Module Backlog" table (IN PROGRESS / BLOCKED) and "Slice
  13 ... (OPEN)": stale versus the closures.
- `STATE.md` "Next Move" and "Gate Status" "NOT STARTED" row / "remain deferred"
  items: contradicted by later sections in the same file (see P).
- `STATE.md` §"Slice 3 Implementation Update" and later historical sections are
  explicitly labelled historical but still carry current-tense imperatives (e.g.
  "Do not begin Transport, Builders, or Silicon before their own API delta and
  ledger rows are written.") that are moot.
- `HANDOFF.md` "Hard constraints"/"Key documents" and "If defects remain": still
  frame slice 13 as the only open item; no slice-14 section.
- `SLICE7_ENGINE_INVESTIGATION.md` top status ("user re-test pending");
  `SLICE8B_PUMP_WORKING.md`/`SLICE8C_REFINERY_WORKING.md` "Do not start the
  next ... until the user approves"; `SLICE10_closure.txt`/`SLICE11_closure.txt`
  "Next: do not start ... until approved" — all superseded (later slices landed).
- `SLICE9_TRANSPORT_INVESTIGATION.md` "Sub-slice plan" still lists 9c/9d/9e/9f/9g
  as DONE/BLOCKED in a mixed state and 9h BLOCKED.
- `API_DELTA.md`, `ASSUMPTIONS.md`, and `FEATURE_LEDGER.md` were not updated for
  slices 13/14 (no `IFullBlockPipe` row in `API_DELTA.md`; only the slice-13
  receive-filter hook is present).
- `BuildCraft-1.5.2\README.md`: upstream build instructions (1.5.2/Gradle,
  "Windows is not currently supported") are unrelated to the 1.8.9 port (which
  builds on Windows with the Gradle 2.7 wrapper).
- `evidence/deployed_slice9d_final_backup\README.txt`: records a superseded jar.

---

## Executive Summary (returned to the calling agent)

- Audited 21 `.md` docs under `BuildCraft porting\BuildCraft-1.8.9\PORTING\`, the 1.5.2 `README.md`, and the `reference\` tree (Forge 1.8.9 sources only — **no docs**). Evidence dir = 481 files (181 `.txt`, 297 `.log`, 52 backup dirs).
- BuildCraft 3.7.4: behavior port from MC 1.5.2 / Forge 7.8.1.738 → MC 1.8.9 / Forge 11.15.1.2318. Release artifact `buildcraft-1.8.9-3.7.4.jar` (1,079,340 B, `9E3DA0A4...`).
- 17 slices reported CLOSED/CLIENT-VERIFIED (1–12, 8a–8c, 9a–9h), plus Phases 0–8 closed; slices 13 (`IPipeReceiveFilter`) and 14 (`IFullBlockPipe`) reported DEPLOYED 2026-11-15, superseding the release jar.
- Two live docs (`FINAL_REPORT.md`, `PORT_PLAN.md`) and `TEST_MATRIX.md`/`FEATURE_LEDGER.md`/`STATE.md` "Next Move" + "Module Backlog" are stale: they say the port is complete/slice 13 open/Transport BLOCKED, contradicting the 2026-11-15 deployment entries (contradictions listed, not resolved).
- Deliberately preserved source bugs (9 documented), fixed port defects (many, e.g. reobf inherited-call `NoSuchMethodError`, 64x32 atlas rejection, `getWorldTime` vs `getTotalWorldTime`, fluid winding, BOM/comma JSON), one accepted residual delta (LP drop filter).
- Rich reusable 1.8.9/Forge knowledge captured (no custom render type, single atlas, model parent+elements rule, GlStateManager, `IRenderFactory` timing, reobf caveat) plus 1.5.2→1.8.9 mappings.
- Client verification is user-supplied only (no `runClient`); server smokes/artifacts verified by hash. `reference\forge-1.8.9\` holds the API authority.
- Report written to `staging\_audit\buildcraft.md` with sections A–Q. No existing files modified.
