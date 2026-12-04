# IC2 Classic Port Documentation Audit

Audit date: 2026-12-04. Read-only audit of the two IC2 Classic port documentation trees.
Paths below are relative to `C:\Users\wassi\Desktop\minecraft mods\` unless absolute.

**Key framing discovery:** the two top-level directories are **not duplicates**. They are two
*separate, parallel* ports of the same mod (IC2 Classic) to the same target (MC 1.8.9), but from
**different upstream versions**:

- `ic2 classic\` — "IC2 Classic **1.7.10** → 1.8.9 faithful port" (`ic2 classic\HANDOFF.md` §title).
- `porting ic2c to 1.8.9 project\` — "IC2 Classic **1.10.2 (v2.6.800)** → 1.8.9" (`...\PORTING\STATE.md` §Mission).

They share many technical lessons but are independent codebases. Where they are compared below,
this version difference must be kept in mind.

---

## A. Document Inventory Table

Size = bytes. "Doc" = prose/status documentation (in scope). "Evidence" = machine/log artifact
(in scope as raw record). "Noise" = excluded per instructions.

### A.1 `ic2 classic\` (upstream 1.7.10)

| Rel path | Purpose/type | Size | Notes |
|---|---|---|---|
| `ic2 classic\PORTING_STATUS.md` | status board | 16,169 | "read this first"; header (line 3) stale (M11/M12-A) vs body |
| `ic2 classic\HANDOFF.md` | session handoff + toolchain/rules | 12,488 | top blockquote mixes several "CURRENT" states |
| `ic2 classic\ARCHITECTURE.md` | source architecture of 1.7.10 | 6,752 | VERIFIED from decompiled source |
| `ic2 classic\API_CHANGES.md` | 1.7.10→1.8.9 mapping tables | 47,539 | PROPOSED/VERIFIED legend; M01–M12 sections |
| `ic2 classic\SOURCE_MAP.md` | per-class REF→port map | 49,549 | rows per milestone |
| `ic2 classic\KNOWN_ISSUES.md` | issue/U/Q ledger | 32,549 | `?`=UNKNOWN `!`=risk, VERIFIED |
| `ic2 classic\MILESTONES.md` | 15-milestone plan | 12,636 | binding workflow |
| `ic2 classic\PORTING_LOG.md` | chronological log | 147,445 | largest doc; 2026-09-14 → 2026-11-30 |
| `ic2 classic\TESTING.md` | per-milestone checklists/results | 37,618 | environment + M01–M12 |
| `ic2 classic\RENDERING_NOTES.md` | rendering system + 1.8.9 TESR rules | 10,252 | |
| `ic2 classic\RENDERING_MIGRATION.md` | TESR→baked migration record | 5,412 | user order 2026-11-30 |
| `ic2 classic\M04_FEASIBILITY.md` | Phase A checkpoint M04 | 20,403 | |
| `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` | cable baked-model investigation | 8,163 | verdict C (keep TESR) |
| `ic2 classic\M04_RECOVERY.md` | interrupted-session recovery | 19,491 | historical |
| `ic2 classic\M05_FEASIBILITY.md` | Phase A/B record M05 | 19,172 | |
| `ic2 classic\M06_FEASIBILITY.md` | Phase A/B record M06 | 28,227 | +§12 deep-read |
| `ic2 classic\M07_FEASIBILITY.md` | Phase A record M07 | 21,958 | |
| `ic2 classic\M08_FEASIBILITY.md` | Phase A record M08 | 16,508 | |
| `ic2 classic\M09_FEASIBILITY.md` | Phase A record M09 | 22,251 | |
| `ic2 classic\M10_FEASIBILITY.md` | Phase A record M10 | 16,847 | |
| `ic2 classic\M11_FEASIBILITY.md` | Phase A record M11 | 19,312 | |
| `ic2 classic\M12_FEASIBILITY.md` | Phase A record M12 | 13,904 | INVESTIGATION COMPLETE |
| `ic2 classic\M13_FEASIBILITY.md` | Phase A record M13 | 36,027 | verdict FEASIBLE |
| `ic2 classic\reference\decompiled-1.7.10\PROVENANCE.md` | provenance of decompiled ref | 1,770 | |
| `ic2 classic\scripts\evidence\smoke-20261129-204827.txt` | smoke evidence | 469 | |
| `ic2 classic\scripts\evidence\smoke-20261129-212230.txt` | smoke evidence | 602 | |
| `ic2 classic\scripts\evidence\smoke-20261130-100302.txt` | smoke evidence | 602 | |
| `ic2 classic\scripts\evidence\smoke-20261130-102853.txt` | smoke evidence | 602 | |
| `ic2 classic\scripts\evidence\smoke-20261130-103911.txt` | smoke evidence | 602 | |
| `ic2 classic\scripts\evidence\smoke-20261130-104802.txt` | smoke evidence | 602 | |
| `ic2 classic\scripts\evidence\smoke-20261130-110542.txt` | smoke evidence | 602 | |
| `ic2 classic\scripts\evidence\smoke-20261130-115415.txt` | smoke evidence | 602 | |
| `ic2 classic\reference\decompiled-1.7.10\jarlist.txt` | **NOISE** — `jar tf` listing | 107,172 | explicitly named in exclusion list |
| `ic2 classic\reference\decompiled-1.7.10\fernflower.log` | **NOISE** — decompiler run log | 1,590,790 | |

### A.2 `porting ic2c to 1.8.9 project\` (upstream 1.10.2)

| Rel path | Purpose/type | Size | Notes |
|---|---|---|---|
| `...\PORTING\STATE.md` | single source of truth for "where are we" | 100,161 | 1,131 lines; Mission + Gate status + artifacts |
| `...\PORTING\PORTING_STATUS.md` | live board | 50,496 | |
| `...\PORTING\PORTING_LOG.md` | chronological log | 261,253 | largest doc in either tree |
| `...\PORTING\API_DELTA.md` | 1.10.2→1.8.9 mapping, evidence keys | 46,877 | `[V]/[F]/[S]/[J]` |
| `...\PORTING\AUDIT.md` | structural faithfulness audit + deferrals | 26,222 | run 2026-11-09 |
| `...\PORTING\FEATURE_LEDGER.md` | partition of all 1389 files | 23,255 | |
| `...\PORTING\ARCHITECTURE.md` | architecture adaptations A–N | 16,964 | |
| `...\PORTING\PORT_PLAN.md` | 15 ordered vertical slices | 11,615 | |
| `...\PORTING\TEST_MATRIX.md` | ledger-row verification matrix | 10,889 | |
| `...\PORTING\FEATURES.md` | parity board | 6,385 | |
| `...\PORTING\ASSUMPTIONS.md` | assumptions A-01..A-15 | 4,418 | |
| `...\PORTING\RENDERING.md` | rendering strategy + 1.8.9 landmines | 4,228 | |
| `...\PORTING\DEPENDENCIES.md` | hard/soft deps | 1,749 | |
| `...\PORTING\FINAL_REPORT.md` | placeholder | 328 | "*Placeholder. Completed at Phase 7...*" |
| `...\scripts\MANUAL_CLIENT_TEST.md` | user-run client checklists | 11,453 | |
| `...\ic2 classic 1.10.2 deompiled\DEOBFUSCATION.md` | deobfuscation note | 3,079 | (folder name misspelled "deompiled") |
| `...\PORTING\evidence\audit_decl.txt` | audit evidence | 1,986 | extends/implements diffs |
| `...\PORTING\evidence\audit_methods.txt` | audit evidence | 11,583 | method-set diffs |
| `...\PORTING\evidence\slice1a_artifact.txt` | artifact record | 1,905 | |
| `...\PORTING\evidence\slice1b_lang_artifact.txt` | artifact record | 1,232 | |
| `...\PORTING\evidence\slice1b_ores_artifact.txt` | artifact record | 3,670 | |
| `...\PORTING\evidence\source_inventory.txt` | 1389-file inventory | 11,211 | |
| `...\PORTING\evidence\phase0_build.log` | build evidence | 2,932 | |
| `...\PORTING\evidence\smoke_server_console.log` | smoke evidence | 21,530 | |
| `...\PORTING\evidence\reloadtest_phase1.log` | reload-test evidence | 20,572 | |
| `...\PORTING\evidence\reloadtest_phase2.log` | reload-test evidence | 20,864 | |
| `...\PORTING\evidence\i1_32_37.png` | **NOISE** — texture artifact | 1,312 | |
| `...\PORTING\evidence\item_1_rows0_3.png` | **NOISE** — texture artifact | 6,759 | |
| `...\PORTING\evidence\treetap_cell36.png` | **NOISE** — texture artifact | 204 | |

`reference/decompiled-1.7.10/` in the `ic2 classic\` tree additionally contains **763 `.java`**
files (`PROVENANCE.md`), and the `porting…\ic2 classic 1.10.2 deompiled\` tree contains **1389
`.java`** files (`DEOBFUSCATION.md`) — excluded as code.

---

## B. Mod Facts

Two distinct port projects; facts stated per project.

### B.1 `ic2 classic\` (upstream 1.7.10)
- **Mod name:** "IndustrialCraft 2 Classic" (`ic2 classic\TESTING.md` §M01: `mods list shows "IndustrialCraft 2 Classic" 2.2.999 with the 13 authors`).
- **Original MC version:** 1.7.10 (`ic2 classic\HANDOFF.md` title: "IC2 Classic 1.7.10 → 1.8.9 faithful port").
- **Target MC version:** 1.8.9, Forge 11.15.1.2318, mappings stable_22, JDK 8, FG 2.1 (`ic2 classic\MILESTONES.md` §Workflow line 4).
- **Upstream source version:** NOT STATED as a single version string beyond the JAR — `ic2 classic\reference\decompiled-1.7.10\PROVENANCE.md`: "Original JAR: `IC2Classic-1.7.10-1.2.6-deobf(2).jar` (3,884,625 bytes...)". `ic2 classic\ARCHITECTURE.md` §Entry & lifecycle records `VERSION="2.0.395-experimental"` and `@Mod(... version="2.2.999")`.
- **PORT STATUS (exact quotes):**
  - `ic2 classic\PORTING_STATUS.md` heading "## Where we are (2026-09-17, M11 user-tested/ACCEPTED, M12 Phase A starting)".
  - `ic2 classic\PORTING_STATUS.md` line 112: "Current milestone: M12 — armor, wearables & protection (Phase A investigation starting; no code, no smoke — 0 of 2 runs spent)."
  - `ic2 classic\KNOWN_ISSUES.md` heading "## M12 (Phase B code-complete 2026-09-17, deployed `3D159342…` — USER TEST PENDING)".
  - `ic2 classic\KNOWN_ISSUES.md` §M10 heading: "## M10 (user-tested 2026-09-17 on `B6D5849F…` — ACCEPTED, M11 ordered...)".
  - `ic2 classic\TESTING.md` §M12 heading: "## M12 user test (Phase B deployed 2026-09-17, `3D159342...` — USER TEST PENDING)".

### B.2 `porting ic2c to 1.8.9 project\`
- **Mod name:** "IndustrialCraft 2 Classic" (`...\PORTING\STATE.md` §Mission; `...\PORTING\PORTING_LOG.md` §P0: `name 'IndustrialCraft 2 Classic', version '2.6.800-1.8.9'`).
- **Original MC version:** 1.10.2, IC2 Classic **v2.6.800** (`...\PORTING\STATE.md` §Mission: "Faithful backport of **IC2 Classic 1.10.2 (v2.6.800)**"; `...\PORTING\ASSUMPTIONS.md` A-03).
- **Target MC version:** 1.8.9 / Forge 11.15.1.2318 / MCP stable_22 / JDK 8 / FG 2.1 / Gradle 2.7 (`...\PORTING\STATE.md` §Mission).
- **Upstream source version:** 1389 `.java` files (`...\PORTING\DEOBFUSCATION.md` §Result: "1389 `.java` files"); `@Mod(version="2.6.800", acceptedMinecraftVersions="[1.10.2]")` (`...\PORTING\ASSUMPTIONS.md` A-03); note "`meta.version=\"2.2.999\"` (the metadata string is an upstream quirk, left as-is)".
- **PORT STATUS (exact quotes):**
  - `...\PORTING\PORTING_STATUS.md` line 3: "**Phase:** 0–3 complete. **Phase 4 — Slice 1 DONE; Milestone 2 ... DONE**".
  - `...\PORTING\PORTING_STATUS.md` line 41: "**Closed 2026-11-28 — L-024a (crops) is CLIENT-VERIFIED and closed**... Next step: **L-063a + ... are CLIENT-VERIFIED ... Do NOT start the next slice until the user approves**".
  - `...\PORTING\PORTING_STATUS.md` §Known bugs: "none open." and §Open questions: "none."
  - `...\PORTING\FEATURES.md` §status per area, e.g. "Rendering core (sprite sheets + custom models) | full | done (Slice 1a, client-verified...)" and "MV/HV + advanced machines | full | not started".

---

## C. Implemented Subsystems

### C.1 `ic2 classic\` (through M12 code, per `KNOWN_ISSUES.md`/`PORTING_STATUS.md`)
- M01 bootstrap/config/module-lockdown (`ic2 classic\KNOWN_ISSUES.md` §Runtime; `PORTING_STATUS.md` §What has been tested).
- M02 atlas/audio/client infra (`ic2 classic\PORTING_STATUS.md` §What M02 verified; `RENDERING_NOTES.md` §M02 spike outcome).
- M03 custom network stack (`ic2 classic\KNOWN_ISSUES.md` #1, #14; `PORTING_STATUS.md` §What M03 verified).
- M04 energy net + wiring/cables/storage/transformers/pads/luminator (`ic2 classic\KNOWN_ISSUES.md` §M04).
- M05 generators incl. render-only nuclear placeholder (`ic2 classic\KNOWN_ISSUES.md` §M05).
- M06 basic processing machines/recipes/upgrades (`...` §M06).
- M07 fluids/cells/fluid machines (`...` §M07).
- M08 advanced machines + scrapbox (`...` §M08).
- M09 nuclear reactors/chambers/planner/enricher (`...` §M09).
- M10 crops (`...` §M10).
- M11 tools/handhelds/vehicles (`...` §M11).
- M12 armor/jetpacks (`...` §M12).
- 2026-11-30 TESR→baked rendering migration for machines/generators/pads/storage/cables (`ic2 classic\RENDERING_MIGRATION.md` §Slices).

### C.2 `porting ic2c to 1.8.9 project\` (per `...\PORTING\PORTING_STATUS.md` §Done)
Scaffold/rendering core (Slice 1a); lang/materials/ores/rubber (1b rev3–8); machine framework + Iron Furnace (1c rev1–5); energy API+net (2a); recipe API (2b); EU machines + generator (2c rev2/rev3); audio subsystem + sound-options GUI; config system; EU storage BatBox/MFE/MFSU/PESU (3a); cables (3b); transformers (3c); generator framework + renewables (5a); fluid generators + fluid adaptation (5b); nuclear reactors + chambers + rods/components (5c); compacted generators + RF producers (5d); network layer L-003; generator gaps GG/GG rev2; automation core + comparator AU; inventory filters + per-tile slot rules (L-052/56); machine upgrade framework (L-042a); upgrade infra (L-042b-1); transport upgrades + filter GUIs (L-042b-2); inventory-management upgrades (L-042b-3); Machine Tool (L-037); ElectricItem core + batteries (L-063a); circuits (L-035a); electric tools (L-041a); armor nano/quantum (L-031a); jetpacks/packs (L-031b); wrenches/EU reader/mowing (L-041b); LV machines L-021a/b/c; crop core (L-024a).

---

## D. Completed Milestones

### D.1 `ic2 classic\` — approved/complete
- `ic2 classic\PORTING_STATUS.md` lines 161–167: "M01: FULLY APPROVED (formal commit `ce0d17a`). M02: APPROVED ... M03: APPROVED ... M04: APPROVED ... M05: APPROVED ... M06: APPROVED ... M07: APPROVED ... M08: APPROVED ... M09: APPROVED (formal commit `c4c2d45`)."
- M10: `ic2 classic\KNOWN_ISSUES.md` §M10 "M10 ACCEPTED"; M11: §M11 "M11 ACCEPTED"; M12 code-complete but "USER TEST PENDING".
- Note contradiction: `PORTING_STATUS.md` also says M10 only "Phase B code-complete" (line 168) and the §Git chain lists formal marker commits for M04–M09 only.

### D.2 `porting ic2c to 1.8.9 project\` — gates passed
- `...\PORTING\STATE.md` §Gate status: P0 legal/toolchain/client-menu ✅; P1 inventory ✅ "1389/1389 files assigned"; P2 API delta ✅; P3 plan ✅; then every Slice gate ✅ (1a–L-024a, incl. crop hotfixes).
- `...\PORTING\STATE.md` §Last passed gate: "MOST RECENT (Hotfix cycle — crops + quantum-boots fall, 2026-11-28): ALL FIXED + CLIENT-VERIFIED (user: "all good")".

---

## E. Remaining / Incomplete Milestones

### E.1 `ic2 classic\`
- M12 — armor: code-complete, "USER TEST PENDING" (`ic2 classic\KNOWN_ISSUES.md` §M12; `TESTING.md` §M12).
- M13 — world/gen/construction/explosives: Phase A complete, verdict "**FEASIBLE**" (`ic2 classic\M13_FEASIBILITY.md` §8 Verdict); "No code written when Phase A closes. Phase B needs explicit user approval."
- M14–M15: NOT STATED as started; defined in `MILESTONES.md` §M14/§M15.
- Formal `milestone 10`/`milestone 11`/`milestone 12` commits pending explicit user approval (`KNOWN_ISSUES.md` headings).

### E.2 `porting ic2c to 1.8.9 project\`
- `...\PORTING\PORTING_STATUS.md` lines 41–44: "Remaining work: **L-024b/L-024c** (crop machines/Cropnalyzer/tea-coffee-mug), the machine sub-slices (**L-021d…**), the tools/armour remainder (**L-041c/L-031c**)."
- `...\PORTING\FEATURES.md`: "MV/HV + advanced machines | full | not started"; "Personal / trade / teleporters | full | not started"; "Misc blocks ... | full | not started"; "Terraformer blueprints | full | not started"; "JEI / Waila / TOP / Baubles integration | full | not started".
- `...\PORTING\PORT_PLAN.md` slices 6–15 partially/not started.
- `...\PORTING\FINAL_REPORT.md`: "*Placeholder. Completed at Phase 7 (after all approved slices).*"

---

## F. Known Bugs

### F.1 `ic2 classic\`
- `ic2 classic\KNOWN_ISSUES.md` §M04: "OPEN: cursor invisible only in IC2 GUIs (clicks work, no log trace)." and "UNATTRIBUTED: cursor invisible in GUIs."
- `ic2 classic\KNOWN_ISSUES.md` §M04 Batch 9b: "STILL OPEN after R9b: cable-hand look ... fibre close-up ... and the untested M04 behaviors (EU numbers, overvoltage, detector/splitter/transformer, foam, luminator light, hoppers, drops, MP sync)."
- `ic2 classic\KNOWN_ISSUES.md` §M10: "One native OpenAL audio-init crash observed (environmental, unrelated, intermittent...)"; and "Root cause of the dispatch failure never found" (invisible crop TESR, polish 1/1b/1c).
- `ic2 classic\KNOWN_ISSUES.md` §M12 (2026-11-29/30): fixed mining-laser `OreDictionary` NPE crash and 13 item icon sheet-index/tint issues, both "user retest pending".
- `ic2 classic\KNOWN_ISSUES.md` §M01 temporary items: "M01-T1 `!` `CreativeTabIC2` uses TEMP vanilla icon stand-ins".

### F.2 `porting ic2c to 1.8.9 project\`
- `...\PORTING\PORTING_STATUS.md` §Known bugs: "none open."
- Open-but-tracked issue items appear as hotfixes "awaiting client re-test": `...\scripts\MANUAL_CLIENT_TEST.md` headings "Hotfix - crop black-patch rendering (L-024a) - SERVER-VERIFIED, awaiting client re-test", "Hotfix - crop right-click NPE (L-024a) - SERVER-VERIFIED, awaiting client re-test", "Slice L-024a ... - SERVER-VERIFIED, awaiting client test".
- `...\PORTING\PORTING_STATUS.md` reactor-chamber hotfix entry: "**Client re-test pending.**"
- `...\PORTING\AUDIT.md` §Result: "the only new decl diff remains `ItemDisplayIcon` missing `ICustomModeledItem`."

---

## G. Previously Solved Problems

### G.1 `ic2 classic\` (cites `KNOWN_ISSUES.md` / `PORTING_LOG.md`)
- Dedicated-server crash from eager `TextureAtlasSprite[]` in `Ic2Icons.addSprite()` (§Runtime: "FIXED (M02) ... lazy-array fix applied").
- TESR vertex-order root cause (black slabs/horizon spikes) (§M04: "`RenderCable.quad()` wrote BLOCK vertices as pos/tex/color/lightmap/normal, but BLOCK = POSITION/COLOR/TEX/LIGHTMAP with no NORMAL").
- TESR lighting (entity GL on vs off) (§M04 polish 3: "New central `RenderCable.preRender/postRender`").
- Opaque-cell zero-light → per-face neighbor brightness (§M04 polish 5).
- Item missingno chain: `builtin/entity` routing → wrong modern parent names → stitched-only texture refs → file-backed slice PNGs (§M04 polish batches 4–7).
- Batch-9b parent+elements JSON rejection (§M04: "1.8.9's deserializer rejects with 'found both'").
- MCP/MIXED jar (`:reobfJar` stale) and `runServer` repack of `build/libs` (§Build hygiene).
- M05 stride-16 slicer bug and up-row bug (§M05 polish 1/2).
- M08 crafting empty-grid/single-log (`instanceof ArrayList` vs 1.8.9 `List` oredict) (§M08 polish 4).
- M12 quantum armour tint (`getColorFromItemStack` calls `getColor()` unconditionally) (§M12 / PORTING_LOG 2026-11-30).
- 2026-11-30 cable registry-name bake key (`"cable"` → `"cableBlock"`) and 64 item-model `display.thirdperson` (`RENDERING_MIGRATION.md` §Post-deploy regression fix).

### G.2 `porting ic2c to 1.8.9 project\` (cites `...\PORTING\AUDIT.md` §Fixed by this audit + `PORTING_STATUS.md`)
- Thermal Generator missing "AM Heat"/"EU/tick" readout (#1); `IClickable` fluid fill never wired (#2); fluid still sprites not stitched (#3); GUI tooltips not drawn (#4); thermal hot-block overlay missing (#5); `SlotReactor` reactor never assigned (#6, source bug); L-003 network substitution removal (#7); missing base `TileEntityBlock` registration causing NBT save failure (#8); unsigned Bit8/16/24 network decode (#9).
- Audio rev2 channel storm, rev3 `ISound` re-play crash, rev5 live volume (`...\PORTING\STATE.md`).
- Reactor-chamber chunk-load recursion `StackOverflowError`; world-join machine-face flicker; frozen GUIs; machine sound-upgrade no-op; machine loop sound sticking; crop right-click NPE/black-patch/atlas-bleed/Ctrl-reveal (`...\PORTING\PORTING_STATUS.md` §Done + hotfix entries).
- 1c rev3 swapped `isVertical`/`isHorizontal` MCP axis helpers (`...\PORTING\STATE.md`).

---

## H. Unresolved Technical Questions / Assumptions / Risks

### H.1 `ic2 classic\` (`ic2 classic\KNOWN_ISSUES.md` §Investigation-phase)
- #2 `?` Exact TE↔block assignment for `BlockMachine` vs `BlockMachine2` — status shows resolved in later milestones but the ledger line remains.
- #6 `?` The 1 `Village`-touching file — identify (trading? M15).
- #13 `?` `IC2.java:1471` `gregtech` oredict-circuit branch — "keep as-is".
- #11 `!` Sprite atlas largest behavior risk; #12 `!` `ru_RU.lang` completeness diff.
- U-items: `ic2 classic\M04_RECOVERY.md` §8 lists U1–U14 status; §M04 U-status "PARTIAL: U2 ... U3 ...".
- M13: `M13_FEASIBILITY.md` E-items (E1–E10) need user sign-off; "E8 Barrel enforceUndetailed unsatisfiable condition ... Default: flag in PORTING_LOG; do not silently change."

### H.2 `porting ic2c to 1.8.9 project\`
- `...\PORTING\API_DELTA.md` §2 Unresolved / to-verify: "`EntityBoat.Type` custom types ... TO VERIFY", "JEI 1.8.9 plugin API surface ... TO VERIFY", "Waila/Baubles 1.8.9 API surface ... TO VERIFY", "`FluidStack` NBT/tag accessors ... TO VERIFY".
- `...\PORTING\ASSUMPTIONS.md` A-02 (source-derived baseline, no live 1.10.2 reference), A-07 (SAVE COMPAT = no, ASSUMED), A-14 (client rows UNVERIFIED-CLIENT).
- `...\PORTING\FEATURE_LEDGER.md` §Top 5 risks (L-010 sprite pipeline, L-004 main-thread scheduling, L-020 meta↔state, L-021/22 ticking, L-060/61 public API).
- `...\PORTING\RENDERING.md` §1.8.9 model-pipeline landmines (parent+elements, `builtin/generated`, `block/cube`).

---

## I. Architecture Decisions

### I.1 `ic2 classic\`
- Faithful port rule: 1.7.10 source highest authority; only mechanical swaps; obvious bugs fixed with `// FIX` markers (`ic2 classic\HANDOFF.md` §4 rules 2–3).
- Keep decompiled rawness (raw `Map`/`List`) (`HANDOFF.md` §4 rule 3).
- Network stack via `FMLIndexedMessageToMessageCodec` (no SimpleNetworkWrapper) (`ic2 classic\ARCHITECTURE.md` §Networking).
- Fully custom energy net (`ARCHITECTURE.md` §Energy).
- Sprite-sheet atlas kept byte-identical + sub-icon stitch, single 1.8.9 atlas (`RENDERING_NOTES.md` §1.8.9 port strategy: "ATLAS DECIDED").
- Cables: TESR kept, baked-cable prototype REJECTED (verdict C) (`M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §I).
- 2026-11-30 superseding decision: TESR → baked for machines/generators/pads/storage/cables, using extended-state unlisted properties (option B) (`RENDERING_MIGRATION.md` §Our obstacle).
- Deploy ritual: build → wide two-direction javap → record hash → deploy with NO gradle before copy → verify Prism copy → smoke LAST (`HANDOFF.md` top / `KNOWN_ISSUES.md` §Build hygiene).
- Server-run rule: `runServer` smoke only twice per milestone (`HANDOFF.md` top).

### I.2 `porting ic2c to 1.8.9 project\`
- Port/adapt/reimplement/stub/drop strategy (`...\PORTING\FEATURE_LEDGER.md` §intro).
- Rendering pipeline ported essentially as-is (`...\PORTING\ARCHITECTURE.md` §A) — do NOT convert to vanilla JSON models.
- Machines expose 16 metadata states; facing/active resolved in `getActualState` (`ARCHITECTURE.md` §I).
- Cables: `ModelCable implements ISmartBlockModel` with `getExtendedState` (`ARCHITECTURE.md` §L).
- TESR kept for dynamic machines/generators by rule "never convert a TESR to baked rendering for performance alone" (`...\PORTING\RENDERING.md` §intro).
- `@NetworkField` sync via ported IC2 `NetworkManager`; Forge GUI-open bridge; `ChunkUpdater` deferred (`ARCHITECTURE.md` §N).
- Post-slice audit ritual mandatory (`...\PORTING\AUDIT.md` §Ritual; `PORT_PLAN.md` §Cross-slice rules).
- Deploy order: build → verify jar → copy to Prism → verify hash → smoke LAST (`...\PORTING\ASSUMPTIONS.md` A-13).

---

## J. Testing Procedures and Results

### J.1 `ic2 classic\`
- Environment fixed: MC 1.8.9 + Forge 11.15.1.2318, stable_22, JDK 8 (`ic2 classic\TESTING.md` §Environment).
- Standard checklist (10 items) (`TESTING.md` §Standard checklist).
- Parity method: expected values from `reference/decompiled-1.7.10/`; screenshot vs decompiled transform math (`TESTING.md` §Parity method).
- Server smoke via `gradlew runServer` reaching `Done`; evidence files `ic2 classic\scripts\evidence\smoke-*.txt` (e.g. `smoke-20261130-115415.txt`: `[PASS] reobf SRG clean`, `[PASS] classes present classes=681`, `[PASS] no probe/test classes probe=0`, `[PASS] sounds present ogg=62`).
- Results recorded per milestone in `TESTING.md` §M04–§M12 and `KNOWN_ISSUES.md` (e.g. M09 "full M09 gameplay pass ... no new issues, M09 declared complete").
- User is the client verifier; assistant never runs client (`HANDOFF.md` §4 rule 4: "Never claim in-game verification you didn't do").
- M12 user test: deployed `3D159342…`, "USER TEST PENDING" (`TESTING.md` §M12).

### J.2 `porting ic2c to 1.8.9 project\`
- Two-sided verification model: `S` server smoke (`scripts/smoke_server.ps1`), `C` client (user), `A` automated (`...\PORTING\TEST_MATRIX.md` §intro).
- Post-slice structural audit (`scripts/audit_port.ps1`) producing `audit_decl.txt`/`audit_methods.txt`; every diff triaged FIXED/DEFERRED (`...\PORTING\AUDIT.md` §Ritual).
- Smoke harness pins `level-seed=1` for deterministic FLAT spawn (`...\PORTING\STATE.md` §Environment facts).
- Results: per-slice gate table (`STATE.md` §Gate status); user confirmations in `...\scripts\MANUAL_CLIENT_TEST.md` (e.g. "Slice L-024a ... CLIENT-VERIFIED").
- Assistant never `runClient` (`STATE.md` §Rules of engagement #1).

---

## K. Reusable Technical Knowledge

### K.1 General MC 1.8.9
- 1.8.9 has ONE texture atlas; `getTextureType()` gone (`ic2 classic\RENDERING_NOTES.md` §Source systems).
- 1.8.9 derives block-state ids as `blockId << 4 | metadata` — only 16 states per block (`...\PORTING\STATE.md` §Key 1.8.9 deltas).
- `TileEntity.getDescriptionPacket`/`onDataPacket` (`S35PacketUpdateTileEntity`) is the TE-description sync; `markBlockForUpdate` queues it (`...\PORTING\STATE.md` §Key deltas).
- Container window properties are **shorts** → split large values into two 16-bit halves (`...\PORTING\STATE.md` §Key deltas; `...\PORTING\ARCHITECTURE.md` §K).
- `net.minecraft.util.math.{BlockPos,AxisAlignedBB}` → `net.minecraft.util.{BlockPos,AxisAlignedBB}` (`...\PORTING\STATE.md`).
- `IBlockState` has no `isFullCube()` → `state.getBlock().isFullCube()` (`...\PORTING\STATE.md`).
- `net.minecraft.block.SoundType` absent → `Block.SoundType` via `setStepSound` (`...\PORTING\STATE.md`).
- 1.9+ `BlockColors`/`ItemColors` registries absent; block tint via `Block.colorMultiplier`, item tint via `Item.getColorFromItemStack` (`...\PORTING\STATE.md`).
- `net.minecraft.util.SoundEvent` does not exist; use String sound names + `sounds.json`; client-side `World.playSoundEffect` is a no-op (`...\PORTING\API_DELTA.md` §1.1; `...\PORTING\STATE.md`).
- No off-hand / `EnumHand`; collapse interact signatures (`...\PORTING\API_DELTA.md` §1.2).
- `ItemStack.EMPTY`→`null`; `stack.stackSize` public field (`...\PORTING\API_DELTA.md` §1.3).
- `OreDictionary.getOreIDs` throws if `stack == null` OR `stack.getItem() == null` (1.7.10 tolerated) (`ic2 classic\PORTING_LOG.md` 2026-11-29).
- `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally; only negative result means "no tint" (`ic2 classic\PORTING_LOG.md` 2026-11-30).
- `EnumHelper.addArmorMaterial` 5-arg form `(name, textureName, durability, reduction, enchant)` (`ic2 classic\API_CHANGES.md` §M12).
- `RenderingRegistry.addNewArmourRendererPrefix` GONE in 1.8.9 (`ic2 classic\API_CHANGES.md` §M12).
- `Item.getRegistryName()` returns a String in 1.8.9 (not `ResourceLocation`) (`...\PORTING\API_DELTA.md` §2.31).
- `ModelResourceLocation` is client-only; eagerly constructing it server-side throws `NoClassDefFoundError` via Forge `SideTransformer` (`...\PORTING\API_DELTA.md` §2.31).
- `MinecraftServer.getPlayerList()` → `getConfigurationManager()`; `OutputBuffer.writeForgeEntry`/`InputBuffer.readForgeRegistryEntry` for 1.8.9 registry interfaces (`...\PORTING\STATE.md`).

### K.2 General Forge
- Forge `Configuration` API identical 1.10.2/1.8.9; `guiFactory` mechanism exists (`...\PORTING\ARCHITECTURE.md` §J).
- `ConfigChangedEvent` exposes public fields (`modID`) not getters (`...\PORTING\ARCHITECTURE.md` §J).
- Forge channel API (`NetworkRegistry.newChannel`, `FMLIndexedMessageToMessageCodec`, `SimpleChannelInboundHandler`, `FMLOutboundHandler`) and `IThreadListener` main-thread scheduling exist on 1.8.9 (`...\PORTING\ARCHITECTURE.md` §N; `ic2 classic\KNOWN_ISSUES.md` #1).
- `@NetworkField` retention must be RUNTIME (`...\PORTING\ARCHITECTURE.md` §N).
- Forge Energy `IEnergyStorage` absent in 1.8.9 (`...\PORTING\ASSUMPTIONS.md` A-12; `...\PORTING\DEPENDENCIES.md`).

### K.3 Version-specific (1.8.9 rendering/model pipeline)
- JSON model may NOT combine `"parent"` + `"elements"` (throws "found both"); sub-cube item models are elements-only (`ic2 classic\RENDERING_NOTES.md` #9; `...\PORTING\RENDERING.md` §landmines).
- Flats use `builtin/generated` (as diamond.json); cubes use `block/cube` (as stone.json) — `item/generated`/bare `cube`/`block/block` do not exist (`ic2 classic\RENDERING_NOTES.md` #6/#9).
- Item JSONs must reference real texture FILEs, never stitched-only sprite names (orphans SubIcons → orange world/missing items) (`ic2 classic\RENDERING_NOTES.md` #5).
- TESR-only blocks (`getRenderType()==2`) ship NO blockstate file (vanilla chest pattern) (`ic2 classic\RENDERING_NOTES.md` #4).
- BLOCK vertex order = POSITION, COLOR, TEX, LIGHTMAP; **no NORMAL** (calling `.normal()` overwrites POSITION) (`ic2 classic\RENDERING_NOTES.md` #1; `...\PORTING\RENDERING.md` §Vertex rules). ITEM = POSITION, COLOR, TEX, NORMAL, PADDING_1B, no LIGHTMAP.
- TESR pass runs with entity GL lighting ON; disableLighting + alpha cutout around BLOCK batches (`ic2 classic\RENDERING_NOTES.md` #2).
- Opaque TESR cells store 0 light; light per-face from neighbor cell (`ic2 classic\RENDERING_NOTES.md` #3).
- `FaceBakery` diffuse: DOWN 0.5, UP 1.0, N/S 0.8, W/E 0.6; `ao=false` where needed (`...\PORTING\RENDERING.md` §Vertex rules).
- Sheet stride = full sheet width, never cell width (`ic2 classic\RENDERING_NOTES.md` #9 STRIDE WARNING; `...\PORTING\RENDERING.md`).
- `LayerHeldItem` applies extra 0.375 scale to `renderType==2` items — do not double-apply (`...\PORTING\RENDERING.md` §landmines).
- 3D ItemBlock cubes need `display.thirdperson` or identity transforms (full-size in hand) (`ic2 classic\RENDERING_MIGRATION.md` §Post-deploy fix).
- Bake is keyed by **blockstate location**, not model location (`...\PORTING\RENDERING.md` §Model location/bake-key rule; `ic2 classic\PORTING_LOG.md` M10 polish 2b).
- `ibakedmodel` has no state argument in 1.8.9 → use Forge `ISmartBlockModel` + `getExtendedState` (`...\PORTING\ARCHITECTURE.md` §L; `ic2 classic\RENDERING_MIGRATION.md`).

### K.4 Mod-specific (IC2 Classic, both upstreams)
- Custom network stack on raw Netty with `FMLIndexedMessageToMessageCodec`, no SimpleNetworkWrapper (`ic2 classic\ARCHITECTURE.md` §Networking; `...\PORTING\ARCHITECTURE.md` §N).
- 84 TileEntities / 34 block classes / 55 Guis / 40 Containers / 625 `Ic2Items` stacks (1.7.10: `ic2 classic\PORTING_STATUS.md` §Key discoveries).
- 1389 source files partitioned into 15 ledger rows (1.10.2: `...\PORTING\FEATURE_LEDGER.md`).
- Sprite-sheet subdivision via `SubIcon extends TextureAtlasSprite` + custom `IBakedModel` pipeline (`...\PORTING\ARCHITECTURE.md` §A).
- `baubles.api` and CraftGuide API bundled inside the JAR (`ic2 classic\PROVENANCE.md`/§External surface).
- MCP axis-helper trap: `EnumFacing.Axis.isVertical`/`isHorizontal` swapped (`...\PORTING\STATE.md`; `...\PORTING\ARCHITECTURE.md`).
- `FloatingTickCount` / jetpack flight via `Platform.resetPlayerInAirTime` (`ic2 classic\API_CHANGES.md` §M12).
- `runServer` repacks `build/libs/*.jar` (both projects independently — `ic2 classic\HANDOFF.md`; `...\PORTING\ASSUMPTIONS.md` A-13).

---

## L. Duplicate Information

- **Between the two top-level dirs:** both document a 1.8.9 IC2 Classic port and repeat the same
  technical lessons: BLOCK vertex order no-NORMAL (`ic2 classic\RENDERING_NOTES.md` #1 vs
  `...\PORTING\RENDERING.md` §Vertex rules); parent+elements ban; `builtin/generated`/`block/cube`;
  sheet stride; `runServer` repack; deploy-before-smoke; ModelResourceLocation server-side;
  oredict null; multi-pass item icon fallback. They are **parallel, not interchangeable** (different
  upstream versions — see framing).
- **Within `ic2 classic\`:** status for M04–M12 is restated in `PORTING_STATUS.md`, `HANDOFF.md`,
  `KNOWN_ISSUES.md`, `TESTING.md`, `API_CHANGES.md`, `SOURCE_MAP.md` and `PORTING_LOG.md`
  (e.g. the M12 `3D159342…` jar appears in `KNOWN_ISSUES.md` §M12, `TESTING.md` §M12 and evidence
  `smoke-20261129-204827.txt`).
- **Within `porting…\PORTING\`:** the same slice statuses are repeated across `STATE.md`,
  `PORTING_STATUS.md`, `FEATURES.md`, `FEATURE_LEDGER.md`, `TEST_MATRIX.md`, `AUDIT.md`,
  `MANUAL_CLIENT_TEST.md` and `PORTING_LOG.md` (e.g. L-024a appears in all of them).
- `...\PORTING\evidence\slice1a_artifact.txt` duplicates the Slice 1a status also in
  `...\PORTING\STATE.md`.
- `...\PORTING\DEOBFUSCATION.md` §Caveats explicitly notes that historical SRG ids quoted in
  `PORTING_LOG.md`/`API_DELTA.md`/`STATE.md` are duplicated in the deobfuscated tree under different
  (MCP) names.

---

## M. Repeated Mistakes

- **Texture-sheet slicer errors, multiple times** (`ic2 classic`): entry-relative instead of
  sheet-stride indexing (`KNOWN_ISSUES.md` §M05 polish 1); `up` row 0 duplicated into all 14 files
  (polish 2); M12 wrong cells / transparency checker (PORTING_LOG 2026-11-30). `RENDERING_NOTES.md`
  #9 calls stride and up-row "bitten once" each and mandates the "84/84 rule, not spot-checks".
- **JSON model mistakes**: modern parent names (`item/generated`, bare `cube`) that do not exist on
  1.8.9 (`KNOWN_ISSUES.md` §M04 polish 6); combining parent+elements (`KNOWN_ISSUES.md` §M04 batch 9b);
  blockstate files shipped as 39-byte stubs (M07 polish 2b); wrong bake key (`ic2 classic\PORTING_LOG.md`
  M10 polish 2b).
- **Wrong registry name in a bake installer** (`"cable"` vs `"cableBlock"`) — `RENDERING_MIGRATION.md`
  §Post-deploy regression fix.
- **MCP/MIXED reobf jars** recurring (M04 incident; batch-8 `C181…`; see `KNOWN_ISSUES.md` §Build hygiene).
- **Stale "read this first" banners**: `ic2 classic\PORTING_STATUS.md` header still says M11/M12-Phase-A
  while §Known problems and `KNOWN_ISSUES.md`/`HANDOFF.md` say M12 Phase B code-complete (see P).
- **Forgetting a base TE registration** (`...\PORTING\AUDIT.md` #8 "the base `TileEntityBlock` ... was
  never registered").
- **Crafting-output type check bug** (`instanceof ArrayList` vs 1.8.9 `List` oredict) — `ic2 classic`
  M08 polish 4.
- **Eager client-only class construction server-side** (eager `TextureAtlasSprite[]`, `ic2 classic` M02;
  eager `ModelResourceLocation[]`, `...\PORTING\API_DELTA.md` §2.31).

---

## N. Repeated Solutions

- **clean build + wide two-direction SRG javap before every deploy** (`ic2 classic\KNOWN_ISSUES.md`
  §Build hygiene; `...\PORTING\TEST_MATRIX.md` §Automated checks #2).
- **Deploy with NO gradle invocation between verify and copy; smoke LAST** (`ic2 classic\HANDOFF.md`;
  `...\PORTING\ASSUMPTIONS.md` A-13; `...\PORT_PLAN.md` §Cross-slice rules).
- **Elements-only sub-cube item models, no parent** (`ic2 classic\RENDERING_NOTES.md` #9;
  `...\PORTING\RENDERING.md`).
- **`builtin/generated` for flats, `block/cube` for cubes** (`ic2 classic\RENDERING_NOTES.md` #6).
- **Slice sheet tiles to file-backed PNGs** (`ic2 classic\KNOWN_ISSUES.md` §M04 polish 7).
- **Force-verify every new sheet family with a full 6-face sweep, no spot-checks** (`ic2 classic\RENDERING_NOTES.md` #9).
- **Null-guard unported item fields** (crop right-click NPE: `...\PORTING\PORTING_STATUS.md`; laser
  oredict NPE: `ic2 classic\PORTING_LOG.md` 2026-11-29).
- **`ao=false` for crossed plant quads; `uvLocked=false` + half-texel UV inset for atlas bleed**
  (`ic2 classic\TESTING.md` §M10; `...\PORTING\PORTING_STATUS.md` crop black-patch entry).
- **Per-face neighbor light for opaque TESR cells** (`ic2 classic\RENDERING_NOTES.md` #3).
- **Thread-schedule packet handling onto the main thread** (`ic2 classic\KNOWN_ISSUES.md` §M04 polish 5).
- **Post-slice structural audit + triage to FIXED/DEFERRED** (`...\PORTING\AUDIT.md` §Ritual).
- **Smoke harness reads both console and `fml-server-latest.log`; whitelists dev-env noise**
  (`...\PORTING\PORTING_LOG.md` §P0).

---

## O. Unverified Assumptions

- `...\PORTING\ASSUMPTIONS.md` A-02: "Behaviour baseline is **source-derived**, not observed: no
  1.10.2 runnable instance was launched." → parity measured against source semantics only.
- `...\PORTING\ASSUMPTIONS.md` A-07: "**SAVE COMPAT = no** ... (ASSUMED)".
- `...\PORTING\ASSUMPTIONS.md` A-11: rendering architecture "**portable**" to 1.8.9 (marked cleared).
- `...\PORTING\ASSUMPTIONS.md` A-14: "Client UI behaviour ... can only be verified by the user's
  in-client test; assistant marks such rows **UNVERIFIED-CLIENT**."
- `ic2 classic\KNOWN_ISSUES.md` §M04 U-status "CLOSED in code ... (in-game proof pending user test)".
- `ic2 classic\M05_FEASIBILITY.md`/`M06_FEASIBILITY.md` legend: `[I]` = inference; `[U]` = unknown.
- `ic2 classic\PORTING_STATUS.md` line 231: "Atlas single-map design DECIDED + implemented (was the
  biggest risk)."
- `ic2 classic\M13_FEASIBILITY.md` §8: "No impossibilities" (a feasibility opinion, not verification).

---

## P. Contradictory Statements (both quotes + paths/headings; NOT resolved)

1. **M12 phase state, `ic2 classic\`:**
   - `ic2 classic\PORTING_STATUS.md` heading: "## Where we are (2026-09-17, M11 user-tested/ACCEPTED, M12 Phase A starting)" and line 112 "Current milestone: M12 ... **Phase A investigation starting; no code, no smoke**".
   - `ic2 classic\KNOWN_ISSUES.md` heading: "## M12 (**Phase B code-complete** 2026-09-17, deployed `3D159342…` — USER TEST PENDING)".

2. **M10 status, `ic2 classic\`:**
   - `ic2 classic\KNOWN_ISSUES.md` §M10 heading: "## M10 (**user-tested 2026-09-17** on `B6D5849F…` — ACCEPTED ...)".
   - `ic2 classic\TESTING.md` §M10 heading: "## M10 user test (polish 2b deployed 2026-09-17, `B3850939…` — **USER RETEST PENDING**)" and `PORTING_STATUS.md` line 408 "Awaiting user retest (crossed plants + bake log lines)."

3. **Last deployed jar, `ic2 classic\`:**
   - `ic2 classic\PORTING_STATUS.md` lines 185–189: "Last deployed JAR: ... (3,846,403 bytes, hash `B3850939` ...) copied to ... (2026-09-17...)".
   - `ic2 classic\HANDOFF.md` line 5: "Deployed jar `12190A73…` in Prism `1.8.9(9)/mods` (clean build GREEN...)". (Both dated 2026-09-17.)

4. **Current milestone / reading order, `ic2 classic\PORTING_STATUS.md`:**
   - Line 112: "Current milestone: **M12**".
   - Lines 173–177: "FRESH AGENTS: read THIS file first, then `PORTING_LOG.md` tail ("**M10 Phase A**" - current state) ... `M10_FEASIBILITY.md`".

5. **HANDOFF top-block self-contradiction, `ic2 classic\HANDOFF.md`:**
   - Line 9: "Next: M12 Phase A ... DO NOT begin Phase B without explicit user approval."
   - Line 12: "Next: M10 user retest (...); on approval: `milestone 10` commit. DO NOT begin M11."
   - Line 14: "Next: M09 user test ... DO NOT begin M10."

6. **Rendering-core status, `porting ic2c to 1.8.9 project\`:**
   - `...\PORTING\FEATURES.md`: "Rendering core (sprite sheets + custom models) | full | **done** (Slice 1a, client-verified...)".
   - `...\PORTING\TEST_MATRIX.md`: "L-010 sprite/SubIcon ... | todo" and "L-011 block renderers ... | todo".

7. **L-000 scaffold status, `porting ic2c to 1.8.9 project\`:**
   - `...\PORTING\FEATURE_LEDGER.md`: "L-000 | Mod entry, lifecycle... | **todo** | Scaffold exists; full port in Slice 1".
   - `...\PORTING\PORTING_STATUS.md`: "Phase 0–3 complete. Phase 4 — **Slice 1 DONE**"; `...\PORTING\STATE.md` §Gate status "Slice 1a gate ✅".

8. **Within-doc PORTING_STATUS M12, `ic2 classic\`:**
   - `ic2 classic\PORTING_STATUS.md` line 113: "Current milestone: M12 ... (Phase A investigation starting; **no code, no smoke** — 0 of 2 runs spent)".
   - `ic2 classic\KNOWN_ISSUES.md` §M12: "smoke Done (2.364s) AFTER deploy (M12 run 1 of 2...)".

9. **Cross-project TESR/baked claim:**
   - `ic2 classic\RENDERING_MIGRATION.md` line 6–8: "Reference (authority): `...\porting ic2c to 1.8.9 project` (the 1.10.2 -> 1.8.9 backport). Verified: it has **zero** `bindTileEntitySpecialRenderer` calls."
   - `...\porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Strategy summary: "Machines/generators with moving parts, lights, animated gauges | TESR | **TESR** (`ClientRegistry.bindTileEntitySpecialRenderer`)".

10. **"Known bugs: none open" vs pending-client hotfixes, `porting ic2c to 1.8.9 project\`:**
    - `...\PORTING\PORTING_STATUS.md` §Known bugs: "none open."
    - `...\scripts\MANUAL_CLIENT_TEST.md` headings: "Hotfix - crop black-patch rendering (L-024a) - SERVER-VERIFIED, **awaiting client re-test**" / "Hotfix - crop right-click NPE (L-024a) - SERVER-VERIFIED, **awaiting client re-test**".

---

## Q. Outdated / Deprecated Docs

- `ic2 classic\M04_RECOVERY.md` — explicitly historical recovery record (reconstructed state after
  interrupted sessions); `M04_RECOVERY.md` §10 "SUPERSEDED by §11".
- `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` — §I verdict C: "KEEP TESR, user decision
  2026-09-15"; the cable-baked approach was **reverted** (`ic2 classic\KNOWN_ISSUES.md` §M04:
  "Baked-cable prototype REJECTED ... `c5bc977` reverts `e317d7d`"). Note this predates the
  2026-11-30 `RENDERING_MIGRATION.md` reversal for cables/machines (itself flagged as a risk there:
  "Cables were previously rejected as baked (`c5bc977`); this pass uses the backport's working
  `ISmartBlockModel` mechanism").
- `ic2 classic\HANDOFF.md` — contains explicit SUPERSEDED banners: "SUPERSEDED (2026-09-14 recovery)"
  and "the ORIGINAL M04 Phase-B handoff, kept HISTORICAL", plus the mixed CURRENT block (see P5).
- `ic2 classic\PORTING_STATUS.md` — header and "Last deployed JAR"/"Files currently being modified"
  sections are stale relative to `KNOWN_ISSUES.md`/`HANDOFF.md` (see P1, P3, P4).
- `ic2 classic\API_CHANGES.md`/`RENDERING_NOTES.md` retain "PROPOSED" rows (e.g. §Mechanical/§Rendering
  tables) for items now implemented elsewhere.
- `...\PORTING\FINAL_REPORT.md` — placeholder ("*Placeholder. Completed at Phase 7...*").
- `...\PORTING\STATE.md`/`PORTING_STATUS.md` retain many "artifact (superseded by …)" entries
  (e.g. "Slice 5b rev2/rev3 artifact (superseded by rev4)", "Audio pass rev3/rev4 artifact (superseded)").
- `...\PORTING\PORTING_LOG.md` contains a template stub "## Slice N — <feature>" at the end.
- `...\PORTING\API_DELTA.md` §Caveats of `...\ic2 classic 1.10.2 deompiled\DEOBFUSCATION.md` explicitly
  warn that SRG ids in `PORTING_LOG.md`/`API_DELTA.md`/`STATE.md` are now MCP names — historical
  entries are "outdated" for grepping but preserved intentionally.

---

## Executive Summary

- **Two separate ports, not duplicates:** `ic2 classic\` ports **1.7.10** (JAR 1.2.6) → 1.8.9; `porting ic2c to 1.8.9 project\` ports **1.10.2 (v2.6.800)** → 1.8.9. They share lessons but are independent.
- **`ic2 classic\` status:** M01–M11 approved/user-accepted; **M12 armor is Phase-B code-complete, user test PENDING**; M13 Phase A complete (verdict FEASIBLE); M14/M15 not started.
- **`porting…` status:** Slices 1a–L-024a built + deployed, most CLIENT-VERIFIED; remaining = L-024b/c, L-021d…, L-041c, L-031c, MV/HV, personal/trade/tele, misc blocks, integrations, polish (`PORTING_STATUS.md`, `FEATURES.md`).
- **Most reusable knowledge** is the 1.8.9 model pipeline: parent+elements ban, `builtin/generated`/`block/cube`, BLOCK quads POSITION/COLOR/TEX/LIGHTMAP (no NORMAL), `ISmartBlockModel`+`getExtendedState`, bake keyed by blockstate, TESR lighting/neighbor-light, sheet-stride slicing (docs: `RENDERING_NOTES.md`, `...\PORTING\RENDERING.md`, `API_DELTA.md`).
- **Recurring mistakes:** sheet-slicer stride/up-row/wrong-cell; JSON parent/display/stub errors; wrong bake registry name; stale MCP/MIXED reobf jars; stale "read-first" banners.
- **Recurring fixes:** clean build + two-direction SRG javap; deploy before smoke (never copy after `runServer`); elements-only models; file-backed slice PNGs; null-guard unported fields; post-slice audit triage.
- **Contradictions left unresolved** (Section P): M12 Phase A vs Phase B; M10 accepted vs retest-pending; last-deployed-jar; current milestone/reading order; rendering "zero TESR" (ic2 classic) vs "machines = TESR" (porting); FEATURES "Rendering core done" vs TEST_MATRIX "L-010/L-011 todo".
- **Biggest documentation quality risk:** status headers kept "CURRENT" while superseded (`PORTING_STATUS.md`, `HANDOFF.md`); treat body/`KNOWN_ISSUES.md`/`STATE.md` as newer, but verify against `PORTING_LOG.md`, never assume completeness from doc claims.
- **Largest files:** `porting…\PORTING\PORTING_LOG.md` (261 KB), `ic2 classic\PORTING_LOG.md` (147 KB), `...\STATE.md` (100 KB); all other docs read directly or via headings.
