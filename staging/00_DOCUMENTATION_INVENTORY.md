# 00 — DOCUMENTATION INVENTORY
### Universal Minecraft 1.8.9 Mod Porting Framework — Stage 0 (Audit Only)

- **Audit date:** 2026-12-04
- **Audit type:** Documentation audit only. **No existing document or source file was merged, rewritten, deleted, renamed, or modified.** The only file created by this stage is this report plus the per-mod detail reports under `staging/_audit/` (see Appendix A).
- **Workspace audited:** `C:\Users\wassi\Desktop\minecraft mods\` (all paths in this document are relative to that directory unless absolute).
- **Framework root:** `C:\Users\wassi\Desktop\minecraft mods\Minecraft-1.8.9-Mod-Porting-Framework\` (was empty before this audit; only `staging/` now exists).
- **Consolidation:** **NOT STARTED.** This document deliberately stops at audit.

---

## 0. How to read this document

### 0.1 Epistemic rules applied (per the task brief)

1. **A port is never treated as complete merely because its documentation says so.**
2. **A proposed solution is never treated as a verified solution.**
3. **A solution from one mod is never assumed to apply to another mod.**
4. **Missing information is never invented**; it is written `NOT STATED`.
5. **Contradictions are never silently resolved**; both sides are quoted and left open.
6. **Every finding cites the exact file path and heading** supporting it.

### 0.2 Verification-level labels used in this document

Every status claim is tagged with the *strongest evidence the documents themselves present*. Because this audit read documents (not builds/runs), these labels describe **what the docs assert**, not independent confirmation.

| Tag | Meaning |
|---|---|
| `ASSERTED` | Stated in documentation only; no evidence artifact cited |
| `BUILD-EVIDENCED` | A compile/reobf/jar-hash log is cited |
| `SERVER-EVIDENCED` | A `runServer` smoke log / boot line is cited |
| `USER-ATTESTED` | “user-verified in Prism” by user statement; no client log by the agent |
| `AGENT-CLIENT-EVIDENCED` | An agent-run client test is documented (**not observed anywhere in this corpus**) |
| `CONTESTED` | Documents disagree about the status (see §7) |

### 0.3 Document purpose taxonomy (used in §2)

`status` · `plan` · `log` · `architecture` · `features/parity` · `bug-list` · `testing` · `handoff/session` · `assumptions` · `evidence` · `reference` · `license/noise`.

### 0.4 Detail reports

Per-mod deep audits (sections A–Q each) live in `Minecraft-1.8.9-Mod-Porting-Framework/staging/_audit/` and are indexed in **Appendix A**. This master file synthesises them; where a claim needs full context, the appendix points to the detail report.

---

## 1. Complete Mod Inventory

### 1.1 Core set named in the task (15 listed locations → 12 distinct mods + 3 duplicate/competing copies)

> **Critical finding:** three of the listed locations are **not the same port** as a sibling location. They share a mod name but have **different upstream source versions and different status**. They must not be conflated. A further two are **byte-identical archive snapshots** of a live tree.

| # | Mod | Location (relative path) | Original MC / upstream | Target | Role of this location | Asserted status | Verification |
|---|---|---|---|---|---|---|---|
| 1 | **Refined Storage** (Tree A) | `refined storage\` | RS **0.7.19** on MC **1.9.4** | 1.8.9 | Competing port A | Docs claim “Port complete: 20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers” | `CONTESTED` — several milestones “gameplay test pending” |
| 2 | **Refined Storage** (Tree B) | `refined storage porting project\` | RS **1.4.21** on MC **1.11.2** | 1.8.9 | Competing port B | “Phase 4, Slice 5 IN PROGRESS”; many slices not started | `ASSERTED` incomplete |
| 3 | **DartCraft** | `DartCraft-1.8.9\` | DartCraft **Beta 0.1.20** on MC **1.5.2** | 1.8.9 | Port | Fragmented; M01–M04 committed; M05–M10 awaiting test; M11 verdict only; M12 partial | `CONTESTED` |
| 4 | **IC2 Classic** (1.7.10 line) | `ic2 classic\` | IC2 Classic **1.7.10** (JAR 1.2.6) | 1.8.9 | Port | M01–M11 accepted; M12 Phase B code-complete, user test pending; M13 verdict feasible; M14/M15 not started | `CONTESTED` |
| 5 | **IC2 Classic** (1.10.2 line) | `porting ic2c to 1.8.9 project\` | IC2 Classic **1.10.2** (v2.6.800) | 1.8.9 | Competing port | Slices 1a–L-024a built/deployed, mostly client-verified; many remaining | `CONTESTED` |
| 5b | **IC2 Classic** (archive) | `archive\ic2 classic\` | (same as #4) | 1.8.9 | **Byte-identical snapshot** of #4 except `PORTING_LOG.md` and `KNOWN_ISSUES.md` | same as #4, older/smaller | duplicate |
| 6 | **Actually Additions** | `actually additions\` | ActuallyAdditions **1.11.2 r110** (fork base r26) | 1.8.9 | Port | Early: M0 baseline done; M1 slices r28–r31 built/deployed; client test pending | `BUILD-EVIDENCED`, `CONTESTED` |
| 7 | **Thermal Expansion Classic** (Copy A) | `thermal expansion classic\` | TE **2.4.6.0 / CoFH Core 1.5.2.5** on MC **1.5.2** | 1.8.9 | Competing port A | Slices 1–6 client-verified/closed; claims no known bugs | `CONTESTED` |
| 8 | **Thermal Series** (Copy B) | `archive\thermal series\` | TE **1.7.10R4.1.5 (4.1.5)** on MC **1.7.10** | 1.8.9 | Competing port B (**not** a duplicate of #7) | 13 machines + device family + 5 dynamos + Energy Cells committed; 1 open bug (white-dot shimmer) | `CONTESTED` |
| 9 | **Mekanism** | `mekanism\` | Mekanism 1.7.10 / original author’s unreleased 1.8.9 branch | 1.8.9 | Continuation + repair | STATE: Phase 4, “None remaining”, deployed, P0-7/P0-8 `USER-ATTESTED`; PORTING_STATUS: client/parity audit “not started” | `CONTESTED` |
| 10 | **BuildCraft** | `BuildCraft porting\` | BuildCraft **3.7.4** on MC **1.5.2** / Forge 7.8.1.738 | 1.8.9 / Forge 11.15.1.2318 | Port | 17 slices CLOSED/client-verified; slices 13/14 DEPLOYED after release; `FINAL_REPORT` stale | `CONTESTED` |
| 11 | **JEI** (Just Enough Items) | `JEI\` | JEI **3.14.8** on MC **1.10.2** / Forge 12.18.3.2254 | 1.8.9 | Port | Phase 4 batch S1–S6 IMPLEMENTED, **UNCOMMITTED**; build GREEN; jar 467 KB; **all 26 test rows `untested`**; slice 7 outstanding; no git repo | `BUILD-EVIDENCED`, `SERVER-EVIDENCED` |
| 12 | **Extra Utilities** | `extrautilities-1.8.9\` | Extra Utilities **1.2.12** on MC **1.7.10** | 1.8.9 | Port | 15 milestones committed; M12/M13 verification `CONTESTED`; ~450 files not started; “Known bugs: none open” | `CONTESTED` |
| 13 | **Baubles** | `baubles\Baubles 1.8.9\` | Baubles **1.5.2** (as shipped in `Baubles 1.12.2\`) | 1.8.9 | Port | `PORT DONE` per status; log headings still “AWAITING USER TEST”; ships 8 slots vs upstream 7 | `CONTESTED` |
| 14 | **Friendly Chests** | `Friendly-Chests-1.8.9\` | MC **1.12.2** (upstream version `NOT STATED`) | 1.8.9 | Port | “implemented, built, deployed” **and** “awaiting user runtime test”; “ALL CHECKS PASSED” | `CONTESTED` |
| 15 | **OpenBlocks** | `openblocks\OpenBlocks-1.8.9\` | OpenBlocks **1.7.4 / 0.11.4** from MC **1.12.2** | 1.8.9 (build Forge 1722; runtime 2318) | Port | 12 features COMPLETED/user-confirmed; 29 blocks + ~30 items not started | `USER-ATTESTED`, `CONTESTED` |

### 1.2 Additional documentation-bearing projects discovered (outside the named list)

These are the same style of AI-assisted porting documentation and are directly relevant to a *universal* framework. They are audited in detail (Appendix A) and included here for completeness.

| # | Project | Location | Original → Target | Status | Verification |
|---|---|---|---|---|---|
| 16 | **offhand** | `offhand\` | vanilla **1.9** → **1.8.9** | M0/M1 done; M2–M4 implemented+committed; M5 rendering mid-tuning; M6 sync not started | `CONTESTED` |
| 17 | **1.8.9fix** (Legacy Fixer) | `1.8.9fix\` | backport of mezz/NoPotionShift → 1.8.9 | Two event fixes (world-join flicker, no-potion-shift); held-item coremod built then **removed** | `CONTESTED` |
| 18 | **Logistics Pipes** | `lp\` | LP 1.5.2 → 1.8.9 | **Plan only**; no implementation; L0–L9 proposed | `ASSERTED` (no artifacts) |
| 19 | **Tinkers’ Construct + Mantle** | `tinkers construct\` | 1.7.10 → 1.8.9 | One feature implemented/compiled/deployed; Mantle embedded as source | `BUILD-EVIDENCED`, `CONTESTED` |
| 20 | **AE1 1.8.9** | `archive\Applied Energistics 1\AE-1.8.9\` | AE1 **rv14.dev2** on MC **1.5.2** → 1.8.9 | Phases 0–1 passed; 2/4 in progress; slices 1–3 closed/client-verified; 4/5 client retest pending | `CONTESTED` |
| 21 | **AE1 1.7.10** | `ae1\port-1.7.10\` | AE1 **1.6.4** → **1.7.10** | Phases 0/1/3 passed; 2/4 in progress; slices 1–3 server-verified; ledger 43/547 | `SERVER-EVIDENCED` |
| 22 | **Applied Energistics 2** | `archive\ae2\` | AE2 rv3 1.7.10 + AE3 1.8.9 fork | README/CONTRIBUTING only | reference |
| 23 | **brainstorming** | `brainstorming\` | from-scratch **Rust** reimplementation of MC **1.8.9** (worldgen + perf) | M1 `worldgen_seed` in progress; 19 parity harnesses asserted | `ASSERTED` (audit ran nothing) |
| 24 | Other reference/tooling trees | `mcp931\`, `dartcraft 1.5.2 decompiled\`, `extra utilities 1.7.10 decompiled\`, `extra utilities 1.12.2 decompiled\`, `thermal+cofh decompiled 1.5.2\`, `1.8.9fix\`, `Sophisticated Mods\` (1.19), `tom storage\` (1.16), `create\`, `carpentersblocks\` | mixed | reference / noise | — |

**Unreferenced external link:** `links.txt` contains a single URL, `https://github.com/65Sanchez69/minecraft-mod-porter` (`links.txt`, line 1). This may be an upstream inspiration for the framework; it is NOT otherwise documented in the corpus.

---

## 2. Documentation Inventory

### 2.1 Purpose classification of all discovered documents

Every document discovered by the audit is classified below. `evidence` directories contain data dumps/logs; `license/noise` files are excluded from knowledge extraction (listed for completeness only).

> Full per-file rows (path, size, heading, purpose, notes) are in the per-mod reports (Appendix A). This table is the consolidated index of **document types per mod**.

| Mod / project | `status` | `plan` | `log` | `architecture` | `features` | `bug-list` | `testing` | `handoff` | `assumptions` | `evidence` |
|---|---|---|---|---|---|---|---|---|---|---|
| Refined Storage A (`refined storage\refined storage 1.8.9\`) | PORTING_STATUS | — | PORTING_LOG | ARCHITECTURE, RENDERING | FEATURES | (in status) | — | — | — | DEPENDENCIES |
| Refined Storage B (`refined storage porting project\PORTING\`) | PORTING_STATUS, STATE | PORT_PLAN | PORTING_LOG | ARCHITECTURE, API_DELTA, RENDERING | FEATURE_LEDGER, FEATURES | (in status) | TEST_MATRIX | STATE | ASSUMPTIONS | evidence\* |
| DartCraft | PORTING_STATUS | — | PORTING_LOG | SOURCE_MAP | MILESTONES, DEVIATIONS | KNOWN_ISSUES | TESTING | HANDOFF | — | — |
| DartCraft feasibility set | — | — | — | — | M01–M12_FEASIBILITY | — | — | — | — | — |
| IC2 Classic (1.7.10 line) | PORTING_STATUS | — | PORTING_LOG | ARCHITECTURE, RENDERING_NOTES, RENDERING_MIGRATION, SOURCE_MAP | MILESTONES, FEATURES | KNOWN_ISSUES | TESTING | HANDOFF | — | scripts\evidence\* |
| IC2 Classic (1.10.2 line) | PORTING_STATUS, STATE, AUDIT | PORT_PLAN | PORTING_LOG | ARCHITECTURE, API_DELTA, RENDERING | FEATURE_LEDGER, FEATURES | (in status) | TEST_MATRIX, MANUAL_CLIENT_TEST | STATE | ASSUMPTIONS, AUDIT | evidence\* |
| Actually Additions | PORTING_STATUS, STATE | PORT_PLAN | PORTING_LOG | ARCHITECTURE, RENDERING, API_DELTA | FEATURE_LEDGER, FEATURES, SLICE | (in status) | TEST_MATRIX | FINAL_REPORT | ASSUMPTIONS | evidence\* |
| Thermal Expansion Classic (Copy A) | PORTING_STATUS, STATE | PORT_PLAN | PORTING_LOG | ARCHITECTURE, API_DELTA, RENDERING | FEATURE_LEDGER, FEATURES | (in status) | TEST_MATRIX, CLIENT_TEST | HANDOFF | ASSUMPTIONS | evidence\* |
| Thermal Series (Copy B) | PORTING_STATUS | — | PORTING_LOG | ARCHITECTURE, RENDERING | FEATURES | (in status) | — | SESSION_HANDOFF | — | FIX_SUMMARY |
| Mekanism | PORTING_STATUS, STATE | — | PORTING_LOG | API_DELTA | FEATURE_LEDGER | (in status) | TEST_MATRIX, USER_TEST_CHECKLIST | STATE | ASSUMPTIONS | evidence logs |
| BuildCraft | STATE | PORT_PLAN | PORTING_LOG (inside STATE/HANDOFF + slice notes) | API_DELTA | FEATURE_LEDGER | (in status) | TEST_MATRIX | HANDOFF, FINAL_REPORT | ASSUMPTIONS | evidence\* (~481 files) |
| JEI | STATE | PORT_PLAN | PORTING_LOG | API_DELTA | FEATURE_LEDGER | — | TEST_MATRIX | STATE | ASSUMPTIONS | evidence\* |
| Extra Utilities | PORTING_STATUS | — | PORTING_LOG | ARCHITECTURE, RENDERING | FEATURES | (in status) | — | — | — | DEPENDENCIES |
| Baubles | PORTING_STATUS | — | PORTING_LOG | ARCHITECTURE, RENDERING | FEATURES | (in status) | — | — | — | DEPENDENCIES |
| Friendly Chests | PORT_STATUS | — | PORTING_LOG | ARCHITECTURE | — | KNOWN_ISSUES | — | — | — | — |
| OpenBlocks | PORT_STATUS | — | PORTING_LOG | ARCHITECTURE | FEATURES | KNOWN_ISSUES | — | — | — | — |
| offhand | PORTING_STATUS | — | PORTING_LOG | ARCHITECTURE, RENDERING | FEATURES | (in status) | — | — | — | DEPENDENCIES |
| 1.8.9fix | — | — | CHANGELOG | ARCHITECTURE | — | — | TESTING | CHECKPOINTS | — | — |
| Logistics Pipes | — | — | — | LP_1.8.9_PORT_DELTA | — | — | LP_1.8.9_VERIFICATION_MATRIX | — | — | — |
| Tinkers’ Construct | BACKPORT_STATUS | — | — | — | — | — | — | — | — | — |
| AE1 1.8.9 | PORTING_STATUS, STATE | PORT_PLAN | PORTING_LOG | ARCHITECTURE, API_DELTA, RENDERING | FEATURE_LEDGER, FEATURES | (in status) | TEST_MATRIX | STATE | ASSUMPTIONS | — |
| AE1 1.7.10 | PORTING_STATUS, STATE | PORT_PLAN | PORTING_LOG | ARCHITECTURE, API_DELTA, RENDERING | FEATURE_LEDGER, FEATURES | (in status) | TEST_MATRIX | STATE | ASSUMPTIONS | evidence\* |
| brainstorming | handoff.md | plan.md | handoff.md (session log) | docs\ARCHITECTURE | — | deviations.toml, docs\deviations | performance-* | handoff.md | — | docs\horizon-* |

### 2.2 Document count summary (approx.)

- **Named/core docs (`.md`)**: ~150 prose files across 15 locations, plus hundreds of evidence `.txt`/`.log` artifacts (BuildCraft `evidence\` alone ≈ 481 files; IC2 evidence logs; AE1 evidence; JEI evidence/scripts).
- **Largest single documents**: `ic2 classic\PORTING_LOG.md` 147 KB; `porting ic2c to 1.8.9 project\PORTING\PORTING_LOG.md` 261 KB; `BuildCraft porting\BuildCraft-1.8.9\PORTING\STATE.md` 143 KB; `BuildCraft ...\TEST_MATRIX.md` 94 KB; `BuildCraft ...\API_DELTA.md` 114 KB; `archive\thermal series\PORTING_LOG.md` 157 KB; `openblocks\OpenBlocks-1.8.9\docs\PORTING_LOG.md` 123 KB; `thermal expansion classic\...\PORTING_LOG.md` 105 KB.

### 2.3 Duplicate information (byte-identical and cross-file)

**Byte-identical file groups (MD5-verified):**

- `archive\ic2 classic\` is a snapshot of `ic2 classic\`. Identical: `API_CHANGES.md`, `ARCHITECTURE.md`, `HANDOFF.md`, `MILESTONES.md`, `PORTING_STATUS.md`, `RENDERING_NOTES.md`, `SOURCE_MAP.md`, `TESTING.md`, `M04_FEASIBILITY.md`, `M05_FEASIBILITY.md`, `M06_FEASIBILITY.md`, `M07_FEASIBILITY.md`, `M08_FEASIBILITY.md`, `M09_FEASIBILITY.md`, `M10_FEASIBILITY.md`, `M11_FEASIBILITY.md`, `M12_FEASIBILITY.md`, `M04_CABLE_BAKED_MODEL_FEASIBILITY.md`, `M04_RECOVERY.md`, `reference\decompiled-1.7.10\PROVENANCE.md`. **Divergent:** `PORTING_LOG.md` (archive 142,706 B / 2113 ln vs live 147,445 B / 2183 ln) and `KNOWN_ISSUES.md` (archive 31,769 B / 477 ln vs live 32,549 B / 488 ln) — the live tree is newer. Heading structure is identical, so the archive is a strictly smaller earlier snapshot.
- `mekanism\Mekanism-1.7.10\docs\Development.md` ≡ `mekanism\Mekanism-1.8.9\docs\Development.md` (byte-identical; both still describe 1.7.10 / Gradle 1.12).
- `archive\thermal series\{CoFHCore-1.7.10,ThermalExpansion-1.7.10,ThermalFoundation-1.7.10}\README.md` are three identical copies (2,751 B).
- `refined storage\refined storage 1.8.9\LICENSE.md` ≡ `refined storage\refined storage 1.9.4\LICENSE.md`.
- `archive\ae2\...1.7.10\CONTRIBUTING.md` ≡ `archive\ae2\...1.8.9-rv3\CONTRIBUTING.md`.

**Intra-document / cross-file duplication (content repeated, not byte-identical):**

- Status/hashes restated across `STATE`, `HANDOFF`, `PORT_PLAN`, `FEATURE_LEDGER`, `TEST_MATRIX`, `SLICE*` and `evidence\*_closure.txt` (BuildCraft — detail report §L).
- IC2 Classic: status duplicated across 6–8 files per project (detail report §L); two `## M01` blocks in `refined storage\...\PORTING_LOG.md` (lines ~8–16 superseded by ~27–35).
- Extra Utilities: `DEPENDENCIES.md` lines 21–22 are verbatim duplicated lines (detail report §L).
- OpenBlocks: completion lists and standing-trap blocks repeated between `ARCHITECTURE.md`, `FEATURES.md`, `PORT_STATUS.md`, `PORTING_LOG.md`.
- All mods: the same toolchain sentence “MC 1.8.9 / Forge 11.15.1.2318 / MCP stable_22 / JDK 8 / ForgeGradle 2.1 / Gradle 2.7” recurs across dozens of files.

---

## 3. Port Status Summary

> **Every status below is documentation-asserted and was NOT independently verified.** “Port complete” statements are frequently contradicted within the same document set (see §7). Where docs disagree, the row is marked `CONTESTED`.

| Mod | Headline status claim (quoted) | Source | Caveat |
|---|---|---|---|
| Refined Storage A | “Port complete: 20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers.” | `refined storage\refined storage 1.8.9\PORTING_STATUS.md` | Same file lists M03/M04/M06/M07/M09/M10 as “gameplay test pending”. |
| Refined Storage B | “Phase 4, Slice 5 IN PROGRESS”; “Not started: Slice 5, Slice 6, Phase 5/6, FINAL_REPORT” | `refined storage porting project\PORTING\STATE.md`, `PORTING_STATUS.md` | Same file says slice 5 committed; drive disks “STILL UNCONFIRMED”. |
| DartCraft | No canonical status line; `PORTING_STATUS.md` “M01–M07: DONE” | `DartCraft-1.8.9\docs\PORTING_STATUS.md` | `TESTING.md` says M03/M05/M06/M07 “AWAITING”. |
| IC2 Classic (1.7.10 line) | M01–M11 “user-tested/ACCEPTED”; M12 “Phase B code-complete … USER TEST PENDING” | `ic2 classic\KNOWN_ISSUES.md`, `PORTING_STATUS.md` | `PORTING_STATUS.md` header still says “M12 Phase A starting; no code, no smoke”. |
| IC2 Classic (1.10.2 line) | Slices 1a–L-024a built + deployed, most CLIENT-VERIFIED | `porting ic2c to 1.8.9 project\PORTING\PORTING_STATUS.md` | `FEATURES.md` “Rendering core done” vs `TEST_MATRIX.md` “L-010/L-011 todo”; “Known bugs: none open” vs `MANUAL_CLIENT_TEST.md` hotfixes “awaiting client re-test”. |
| Actually Additions | M0 “DONE — awaiting user client test”; M1 slices r28–r31 built/deployed | `actually additions\PORTING\PORTING_STATUS.md`, `SLICE.md`, `STATE.md` | `FINAL_REPORT.md` says “Phase 0 complete, M1–M9 pending”; artifact is r31, newest smoke targets r27. |
| Thermal Expansion Classic A | Slices 1–6 client-verified/closed; known bugs “(none)” | `thermal expansion classic\...\PORTING_STATUS.md` | `STATE.md` §Next action still says slice 6 “awaiting the user’s client test”; `FEATURE_LEDGER.md` rows still “not-started”. |
| Thermal Series B | 13 machines + devices + 5 dynamos + Energy Cells committed | `archive\thermal series\PORTING_STATUS.md` | One open bug (white-dot shimmer §5); Dynamos COMPLETE vs RENDERING IMPLEMENTED. |
| Mekanism | STATE: Phase 4, “None remaining”, jars deployed, P0-7/P0-8 user-verified | `mekanism\PORTING\STATE.md` | `PORTING_STATUS.md`: “First user-visible deployment” in progress; client/parity audit NOT STARTED. |
| BuildCraft | 17 slices CLOSED/CLIENT-VERIFIED; slices 13/14 DEPLOYED | `BuildCraft porting\...\STATE.md` | `STATE.md` “Next Move: None – the port is complete and RELEASED” vs same file “Open: slice 13”; `FINAL_REPORT.md` says RELEASED but omits slices 13/14. |
| JEI | “Phase 4 batch S1–S6: IMPLEMENTED, UNCOMMITTED”; build GREEN; jar 467 KB | `JEI\PORTING\STATE.md` | All 26 `TEST_MATRIX.md` rows `untested`; slice 7 outstanding; no git repo. |
| Extra Utilities | 15 milestones committed; “Known bugs: none open.” | `extrautilities-1.8.9\PORTING_STATUS.md` | M12/M13 “committed unverified” vs “All user-verified”; ~430–450 files not started. |
| Baubles | “Committed as M3b batch — PORT DONE.” | `baubles\Baubles 1.8.9\PORTING_STATUS.md` | `PORTING_LOG.md` M2/M3a/M3b headings still “AWAITING USER TEST”. |
| Friendly Chests | “implemented, built, deployed — awaiting user runtime test” / “ALL CHECKS PASSED” | `Friendly-Chests-1.8.9\docs\PORT_STATUS.md` | Both statements in the same file; “Next action” names instance `1.8.9(6)` though test instance is `1.8.9(9)`. |
| OpenBlocks | 12 features COMPLETED, all user-confirmed; “no open problems” | `openblocks\OpenBlocks-1.8.9\docs\PORT_STATUS.md` | `KNOWN_ISSUES.md` #8 “FIXED … not user-verified”; `ARCHITECTURE.md` `## Open` still lists closed items; `FEATURES.md` “deployed, awaiting retest”. |

**Cross-cutting status observation:** no document in the entire corpus shows an **agent-run client test** (`AGENT-CLIENT-EVIDENCED`). Client behaviour is consistently `USER-ATTESTED`. Server verification is scripted (`runServer` smokes) for BuildCraft, IC2, JEI, Mekanism, Thermal, Actually Additions, AE1, but **absent** for Baubles, Friendly Chests, Extra Utilities, DartCraft, OpenBlocks, IC2 Classic 1.7.10 line.

---

## 4. Knowledge Coverage

This section maps the reusable knowledge found. **Coverage does not imply correctness or transferability.** Each entry cites where it is documented.

### 4.1 General Minecraft 1.8.9 knowledge (recurring across mods)

| Topic | Where documented (examples) |
|---|---|
| `Forge` event-bus ID is capital-F | `baubles\Baubles 1.8.9\PORTING_LOG.md`; `Friendly-Chests-1.8.9\docs\PORTING_LOG.md` |
| No `ItemStack.isEmpty()` / `ItemStack.EMPTY` (null instead) | `baubles\...\PORTING_LOG.md`; `porting ic2c...\PORTING\API_DELTA.md`; `actually additions\PORTING\API_DELTA.md` |
| No `ModelRegistryEvent` (model binding in preInit / `ModelBakeEvent`) | `baubles\...\PORTING_LOG.md`, `RENDERING.md`; `Friendly-Chests-1.8.9\docs\PORTING_LOG.md` |
| Language filenames must be uppercase | `baubles\...\PORTING_LOG.md` (M3a); `Friendly-Chests...` |
| `GuiContainer` darkens its own background (no manual dim) | `baubles\...\PORTING_LOG.md` (M3b) |
| 1.8.9 caches GL state → `GlStateManager` mandatory | `BuildCraft porting\...\API_DELTA.md`; `AE1 ...\API_DELTA.md`; `archive\thermal series\RENDERING.md` |
| No `IIcon`; models are JSON; textures stitched into one atlas | `ic2 classic\RENDERING_NOTES.md`; `porting ic2c...\PORTING\RENDERING.md`; `extrautilities-1.8.9\RENDERING.md` |
| BLOCK quads carry POSITION/COLOR/TEX/LIGHTMAP, **no NORMAL** | `ic2 classic\RENDERING_NOTES.md`; `porting ic2c...\PORTING\RENDERING.md` |
| No per-quad diffuse opt-out | `extrautilities-1.8.9\PORTING_LOG.md` |
| `RendererLivingEntity` flip requires roll 170 | `extrautilities-1.8.9\RENDERING.md` |
| `ForgeHooks.onPickBlock` uses strict matching | `extrautilities-1.8.9\PORTING_LOG.md` |
| `ItemCameraTransforms` / `display` block controls held transform | `DartCraft-1.8.9\docs\M02/M06/M08_FEASIBILITY.md`; `extrautilities-1.8.9\PORTING_LOG.md`; `refined storage porting project\PORTING\RENDERING.md` |
| `displayGuiScreen(null)` substitutes a fresh `GuiMainMenu` when `theWorld==null` | `1.8.9fix\docs\INVESTIGATION.md` |
| No `PotionShiftEvent` in 1.8.9 | `1.8.9fix\docs\INVESTIGATION.md` |
| Non-square textures are rejected by the model stitcher | `DartCraft-1.8.9\docs\DEVIATIONS.md`; IC2 slice PNGs |
| `register(Class)` registers nothing on 1.8.9 | `Friendly-Chests-1.8.9\docs\PORTING_LOG.md` |
| Blockstate/model bake is keyed by blockstate; `getExtendedState` for `ISmartBlockModel` | `ic2 classic\RENDERING_NOTES.md`; `AE1 ...\PORTING\RENDERING.md` |
| BLOCK `renderType` -1 means TESR; `builtin/entity` for entity models | `DartCraft-1.8.9\docs\M02_FEASIBILITY.md`; `thermal expansion classic\...\PORTING_LOG.md` `S1-D4` |

**Richest single source of vanilla-1.8.9 traps:** `brainstorming\docs\...` + `handoff.md` (HashMap iteration order, RNG draw order, biome-cache transposition `x+z*16` vs `z+x*16`, cave-vs-ravine lava/meta, height-map opacity, structure grid seeds, id/meta traps) — `brainstorming.md` §K.1.

### 4.2 General Forge knowledge

- `@ObjectHolder` side effects + static-field `<clinit>` hazard + `SideTransformer` force-load — `mekanism\PORTING\PORTING_LOG.md` (P0-1/P0-2), `API_DELTA.md`.
- FML bus vs Forge bus (1.8.9) → unified later — `JEI\PORTING\API_DELTA.md` `## C`; `mekanism`.
- `IForgeRegistryEntry` / registry names; `getRegistryName()` String→`ResourceLocation` — `JEI\PORTING\PORTING_LOG.md`; `actually additions\PORTING\API_DELTA.md`.
- `MCMultiPart` replaces `ForgeMultipart` on 1.8.9 (partial migration) — `mekanism\PORTING\PORTING_LOG.md`, `FEATURE_LEDGER.md`; `refined storage porting project\PORTING\ASSUMPTIONS.md`; `extrautilities-1.8.9\DEPENDENCIES.md`.
- `ModelBakeEvent`, `IStateMapper`, `ISmartBlockModel`, `ModelResourceLocation` — `mekanism` P0-1/P0-2; `BuildCraft porting\...\API_DELTA.md`, `STATE.md`; `refined storage porting project\PORTING\STATE.md`.
- Access Transformers re-derived for `stable_22` — `JEI\JEI-1.8.9\src\main\resources\jei_at.cfg`; offhand/Friendly Chests AT usage.
- Reobfuscation trap: inherited-call `NoSuchMethodError`; two-direction SRG `javap` verification — `BuildCraft porting\...\FINAL_REPORT.md`; `ic2 classic\...`.
- `shouldRefresh` identity rule — `mekanism\PORTING\...`; Friendly Chests `KNOWN_ISSUES.md`.
- Capability system + RF energy substitution (`cofh.api.energy` / RedstoneFlux) — `refined storage porting project\PORTING\API_DELTA.md`; `mekanism` P0-3; `actually additions\PORTING\API_DELTA.md`.

### 4.3 Version-specific knowledge (source → 1.8.9)

| Source version | Mods | Representative content |
|---|---|---|
| 1.5.2 → 1.8.9 | DartCraft, BuildCraft, Thermal Classic A, AE1 1.5.2 | Block/IIcon removal, packet stack rewrite, `BlockContainer` renderType -1, TE changes (`DartCraft` M01–M12; `BuildCraft` `API_DELTA.md`; Thermal `API_DELTA.md`) |
| 1.6.4 → 1.7.10 | AE1 1.7.10 | `API_DELTA.md` mappings, `GlStateManager` caching lesson |
| 1.7.10 → 1.8.9 | IC2C (both), Extra Utilities, Mekanism, Thermal Series B, Tinkers, AE1? | ISBRH→baked, multipart→MCMultiPart, `getWorldTime` vs `getTotalWorldTime`, TE/meta preservation |
| 1.9/1.9.4 → 1.8.9 | Refined Storage A, offhand | `PotionType`/`PotionUtils` absence, NBT slot 150/byte −106 (offhand), offhand vanilla 1.9 authority |
| 1.10.2 → 1.8.9 | IC2C 1.10.2 line, JEI | `getRecipes()` confusion, `getRegistryName` String→ResourceLocation, event getters→fields, `IChunkProvider`, `FakeClientPlayer`, `Minecraft.isRunningOnMac`, `Property.comment`, `CommandEvent.exception` |
| 1.11.2 → 1.8.9 | Refined Storage B, Actually Additions | Capabilities, energy/text/hand/sound APIs, registry/asset `snake_case` debate, `MOD_ID` case bug |
| 1.12.2 → 1.8.9 | OpenBlocks, Friendly Chests, Baubles | No `getStateForPlacement`, no `fromPos`, `hasWorldObj`, no DataFixers, `SoundEvent` deltas, per-mod ASM transformer targets absent on 1.8.9 |

### 4.4 Mod-specific knowledge

Captured per mod in the detail reports’ §K.4 (e.g. IC2 cable bake, Extra Utilities drum roll, BuildCraft engine/pipe mechanics, Thermal machine/dynamo numbers, DartCraft engine/infuser/tome numbers, AE1 cable two-pass render, Offhand mixing specifics, Offhand `@Invoker`/`@Accessor` superclass limitation, Tinkers feature).

### 4.5 Knowledge-coverage gaps

- No central document defines the **canonical 1.8.9 target stack** (the exact Forge/MCP/JDK/Gradle/FG versions are repeated in prose but never consolidated).
- 1.8.9 knowledge is spread across ~150 files; there is no topic index (this audit is the first).
- Forge API knowledge is entangled with mod-specific narrative and rarely separated.
- `brainstorming` (vanilla traps) and the Forge mod ports have **no cross-references** despite overlapping 1.8.9 subject matter.

---

## 5. Repeated Problems and Solutions

> These are patterns that recur **across independently documented mods**. Repetition is reported as an observation only; it is **not** a claim that a fix in one mod is correct or transferable to another.

### 5.1 Repeated mistakes

1. **Stale status/banner headers.** “CURRENT”/dated headers left on superseded content: IC2 `PORTING_STATUS.md`/`HANDOFF.md`; DartCraft `PORTING_STATUS.md` header (2026-10-04 with 2026-12-03 content); Mekanism `STATE.md`; Actually Additions `PORTING_STATUS.md`/`STATE.md`; Thermal `STATE.md`; JEI `TEST_MATRIX.md`; BuildCraft `FINAL_REPORT.md`/`PORT_PLAN.md`; offhand `PORTING_STATUS.md`.
2. **Missing/incorrect `display` transforms** → held/inventory models wrong or mis-oriented: DartCraft (M02/M06/M08), Extra Utilities (M3h/M12/M15), Refined Storage (held-transform fix), Baubles (M3a held-size).
3. **Wrong resource path / case sensitivity** → `missingno`/model errors: Mekanism CTM case (P0-6), IC2 bake registry name, Extra Utilities M12 registration regression, OpenBlocks early MRL theory.
4. **Stale reobf/incremental jar deployed** instead of a clean build: Refined Storage B (4 reobf incidents), IC2 (“stale MCP/MIXED reobf jars”), Mekanism, JEI, BuildCraft (reobf inherited-call `NoSuchMethodError`).
5. **Client-only classes reachable from server** (`IStateMapper`/`ModelResourceLocation`/`@ObjectHolder`): Mekanism P0-1/P0-2; Baubles; Refined Storage.
6. **`register(Class)` migration never runs on 1.8.9**: Friendly Chests (`PORTING_LOG.md` Session 8/9).
7. **Texture-format violations** (non-square, wrong dimensions, wrong alpha) rejected or orphaned: DartCraft DEVIATIONS; IC2 slice PNGs; Actually Additions (93 orphan textures).
8. **TESR-vs-baked indecision** repeated across rendering-heavy mods: IC2 cable bake (rejected then adopted via `ISmartBlockModel`), Extra Utilities M3 (TESR→baked), Thermal (`S1-D4` TESR → `CF1-3` baked), OpenBlocks Fan.
9. **Dangling evidence references** (docs cite files that do not exist): Actually Additions `smoke-server-last.log`; Thermal `TEST_MATRIX.md` `.ps1`/`.log`; AE1 `slice2_smoke.txt` etc.; JEI release Prism test.
10. **Verification-state inflation** (“user-verified” asserted where the log says “pending”): Extra Utilities M12/M13; Baubles; Friendly Chests; Refined Storage A; OpenBlocks #8; JEI.
11. **Integration/dependency classpath clashes** (RF API skew): Refined Storage B vs Actually Additions; Thermal Series B `FIX_SUMMARY.md` vs `PORTING_STATUS.md`.
12. **Offline build/Gradle friction** (wrapper, offline mode): 1.8.9fix, offhand, Mekanism, Actually Additions.

### 5.2 Repeated solutions

1. **`ModelBakeEvent` + blockstate-keyed bake + `ISmartBlockModel`/`getExtendedState`** for custom block models — IC2, AE1, Extra Utilities, BuildCraft.
2. **`builtin/generated` parent + elements-only models** for items; avoid parent+elements combos — IC2, AE1, JEI, BuildCraft.
3. **`GlStateManager` everywhere** because 1.8.9 caches GL state — BuildCraft, AE1, Thermal, OpenBlocks.
4. **`IStateMapper`/`ModelResourceLocation`** for blockstate→model selection — Mekanism, BuildCraft.
5. **Server/client separation** (`@SideOnly`, side proxies, `@ObjectHolder` care) — Mekanism, Baubles, Refined Storage.
6. **`SimpleNetworkWrapper` + `addScheduledTask`** for networking; tick-drained queue where 1.7.10 lacked server `addScheduledTask` — Extra Utilities, BuildCraft, AE1.
7. **SRG-direct, refmap-less mixins** and ATs — offhand (CleanMix 0.7.2 on Gradle 2.7), Friendly Chests, JEI.
8. **Clean build + two-direction SRG `javap` + deploy-before-smoke** discipline — IC2, BuildCraft, Mekanism.
9. **Two-pass / unlisted-state cable & controller rendering**; blockstate `block/` prefix — IC2, AE1.
10. **`getEffectiveSide()` guard** for single-player grid/NPE issues — AE1.
11. **Case-normalising asset linter** — Mekanism (`asset-lint.ps1`), Actually Additions (asset lint).

---

## 6. Documentation Gaps

### 6.1 Systemic gaps

1. **No canonical source of truth per mod.** Status is duplicated across 6–8 files with divergent dates (worst: BuildCraft, IC2 Classic, Refined Storage B). No file is declared authoritative.
2. **No machine-checkable evidence index.** Docs cite evidence paths that often do not exist on disk (see §5.1 #9). Nothing fails when a reference dangles.
3. **No agent-run client verification anywhere.** Client status rests on user attestation; `USER-ATTESTED` is the ceiling observed.
4. **No dedicated-server test for several mods** (Baubles, Friendly Chests, Extra Utilities, DartCraft, OpenBlocks, IC2 Classic 1.7.10 line).
5. **Competing ports unreconciled.** Refined Storage (A vs B), Thermal Expansion (Classic vs archive), IC2 Classic (1.7.10 vs 1.10.2) each have two independent codebases targeting the same 1.8.9 output with no arbitration document.
6. **Upstream/source provenance incomplete.** Friendly Chests upstream version `NOT STATED`. Refined Storage B source “1.4.21” is unverified because its changelog tops out at 1.4.20. Extra Utilities has no LICENSE/README. AE1 permission “Not stated”. Baubles ships no LICENSE file.
7. **No bug tracker per mod.** “Known bugs: none open” coexists with pending-client hotfix tables (IC2 1.10.2 line; OpenBlocks; Extra Utilities).
8. **Toolchain facts are environment-coupled and undocumented as a contract** (e.g. machine-specific JDK path `C:\Program Files\Eclipse Adoptium\jdk-8.0.492.9-hotspot` in Baubles/Friendly Chests).
9. **Shared evidence base is undocumented.** Baubles and Friendly Chests both derive 1.8.9 ground truth from a shared decompiled tree `drum-port-1.8.9/build/tmp/recompileMc/sources` but no document owns or versions it.
10. **No consolidated 1.8.9/Forge knowledge base** despite ~150 files of overlapping lessons.
11. **Duplicated archive copies are not labelled as archives.** `archive\ic2 classic\` looks live; only byte comparison reveals it is a snapshot.
12. **No deprecation registry.** Superseded sections are kept in place without a machine-readable “superseded by” pointer (though several carry prose banners).

### 6.2 Per-mod gap highlights

- **Refined Storage A:** claims completeness while 6 milestones remain “gameplay test pending”; no test matrix.
- **Refined Storage B:** 7 open blocking questions never struck after being answered; drive disks “STILL UNCONFIRMED”.
- **DartCraft:** no canonical status line; `KNOWN_ISSUES.md` #5 still says “DEFER, no code” while `SOURCE_MAP.md` says M11 unblocked.
- **IC2 Classic (both):** “read-first” banners point at superseded milestones; `FINAL_REPORT.md` placeholder.
- **Actually Additions:** smoke evidence targets r27 while artifact is r31; 93 orphan textures undocumented as a plan.
- **Thermal (both):** `FEATURE_LEDGER.md` rows stale vs `FEATURES.md`; `FIX_SUMMARY.md` is a single-issue snapshot with no version/date.
- **Mekanism:** `Development.md` is a byte-identical 1.7.10 doc shipped in the 1.8.9 tree; crash evidence shows the “not deployed” `MekanismAll` jar actually loaded.
- **BuildCraft:** `FINAL_REPORT.md` predates slices 13/14; no slice-14 rows anywhere.
- **JEI:** entire `TEST_MATRIX.md` untested; uncommitted; no git repo; `mcmod.info` placeholders `${version}`/`${mcversion}`.
- **Extra Utilities:** M12/M13 three-way verification conflict; counts 430/450/484 disagree.
- **Baubles:** status “PORT DONE” vs log “AWAITING USER TEST”; temporary 8th slot pending offhand.
- **Friendly Chests:** ARCHITECTURE §5 “NOT yet implemented” vs PORT_STATUS implemented.
- **OpenBlocks:** `ARCHITECTURE.md` `## Open` lists closed items; Fan root cause “NEVER isolated”; survival hand-hiding “unproven”.
- **offhand / 1.8.9fix / LP / Tinkers / AE1:** LP has no implementation docs beyond a delta + verification matrix; AE1 evidence files absent; Tinkers single-feature status self-contradicts; 1.8.9fix test matrices blank.
- **brainstorming:** `oracle/README.md` and `tools/README.md` stale; `deviations.toml` empty but deviation registry described as a core feature.

---

## 7. Contradictions

> **Not resolved.** Both statements are quoted with their file + heading. This is a representative but substantial set; the complete verbatim catalogue is in the per-mod reports §P.

### 7.1 Refined Storage

1. Message count: `17 packets` (`refined storage\refined storage 1.8.9\FEATURES.md`, `ARCHITECTURE.md`) vs `19 messages` (`PORTING_STATUS.md`).
2. StorageDrawers/MFR “DROPPED per user” (`ARCHITECTURE.md`) vs M09 “Storage Drawers compat … deployed” (`PORTING_STATUS.md`).
3. Tree B Slice 5 “uncommitted tree” (title) vs “COMMITTED 2026-10-09 as 74194a5” (same file).
4. Tree B JEI “DROP all” (`STATE.md`, `FEATURE_LEDGER.md`) vs “RESTORED 2026-10-09 as soft-dep” (`DEPENDENCIES.md`).
5. Two trees target the same mod/version from different sources; no authority named (`PORTING_STATUS.md` vs `STATE.md`).

### 7.2 IC2 Classic (two lines)

6. `ic2 classic\PORTING_STATUS.md` “M12 Phase A investigation starting; no code, no smoke” vs `KNOWN_ISSUES.md` “M12 Phase B code-complete … USER TEST PENDING”.
7. `ic2 classic\KNOWN_ISSUES.md` M10 “user-tested … ACCEPTED” vs `TESTING.md` M10 “USER RETEST PENDING”.
8. Last deployed jar: `PORTING_STATUS.md` `B3850939` vs `HANDOFF.md` `12190A73`.
9. `ic2 classic\RENDERING_MIGRATION.md` “backport … has zero `bindTileEntitySpecialRenderer` calls” vs `porting ic2c...\PORTING\RENDERING.md` “machines … TESR (`ClientRegistry.bindTileEntitySpecialRenderer`)”.
10. `porting ic2c...\PORTING\PORTING_STATUS.md` “Known bugs: none open” vs `scripts\MANUAL_CLIENT_TEST.md` hotfixes “awaiting client re-test”.

### 7.3 DartCraft

11. `HANDOFF.md` “M01 has none [feasibility doc]” vs `docs\M01_FEASIBILITY.md` exists.
12. `SOURCE_MAP.md` M01/M02 “commit pending” vs `MILESTONES.md` “committed”.
13. `PORTING_STATUS.md` “M01–M07: DONE” vs `TESTING.md` M03/M05/M06/M07 “AWAITING”.
14. `PORTING_LOG.md` infuser “no bug found” vs `KNOWN_ISSUES.md` #9 re-opened/fixed.
15. `M11_FEASIBILITY.md` “No BC API to compile against” vs `M12_FEASIBILITY.md` UPDATE “DartCraft now compiles against [BuildCraft 3.7.4]”.

### 7.4 Actually Additions

16. `PORTING_STATUS.md` M1 “not started” vs `SLICE.md`/`STATE.md` M1 r28 in progress.
17. `FINAL_REPORT.md` “Phase 0 complete, M1–M9 pending” vs `STATE.md` phases 0–3 passed.
18. Naming: `FEATURE_LEDGER.md` snake_case rename required vs `ASSUMPTIONS.md` “REVOKED — user curates”.
19. Evidence `FINAL_REPORT.md` cites `evidence/smoke-server-last.log` (absent).

### 7.5 Thermal Expansion (two copies)

20. Copy A `STATE.md` “Slice 6 … awaiting the user’s client test” vs same file “slice 6 CLOSED”.
21. Copy A `RENDERING.md` “baked models cannot blend” vs `STATE.md` “that claim is false”.
22. Copy A `FEATURE_LEDGER.md` C/T rows “not-started” vs `FEATURES.md` “done”.
23. Copy A energy API collision `S1-D1` vs `S2-D7` “collision fear was unfounded”.
24. Copy B `FEATURES.md` Dynamos “[x] COMPLETE” vs `RENDERING.md` “[~] IMPLEMENTED” vs `PORTING_STATUS.md` “pending user verification”.
25. Copy B `PORTING_STATUS.md` §4 “No other feature may begin until the Pulverizer…” vs §1 thirteen machines committed.
26. `FIX_SUMMARY.md` fix (reflection in `TileMachineBase.applyClientEnergy()`) vs `PORTING_STATUS.md` §6 fix (`EnergyStorageAdv` subclass) for the same classpath symptom.
27. Cross-copy: Copy A source “MOD_ID v2.4.6.0 + CoFH Core v1.5.2.5” vs Copy B “v1.7.10R4.1.5”.

### 7.6 Mekanism

28. Asset linter “not yet written” (`TEST_MATRIX.md`) vs “Currently: 0 missing (372 JSON files)” (`BUILD_AND_DEPLOY.md`) vs “Built the asset linter” (`PORTING_LOG.md` FIX-6).
29. `/mk version` exists (`FEATURE_LEDGER.md` A24) vs removed (`PORTING_LOG.md` FIX-9).
30. “First user-visible deployment” in progress (`PORTING_STATUS.md`) vs “deployed to the Prism instance” + P0-7/P0-8 “user-verified” (`STATE.md`).
31. “4 P0 crash fixes” (`PORTING_STATUS.md`) vs nine P0 rows.
32. `Mekanism-1.8.9\docs\Development.md` “developed for Minecraft 1.7.10” vs `README.md` “# Mekanism for Minecraft 1.8.9 #”.
33. Crash reports load `MekanismAll-*.jar` which `BUILD_AND_DEPLOY.md` says is “not deployed”.

### 7.7 BuildCraft

34. `STATE.md` “None – the port is complete and RELEASED” vs same file “Open (in progress): slice 13”.
35. `FINAL_REPORT.md` “RELEASED … signed off” vs `PORT_PLAN.md`/`SLICE13` “reopens the closed release”.
36. Slice 13 `TEST_MATRIX.md` “(OPEN) … DEFERRED” vs `SLICE13_LP_HOOK_INVESTIGATION.md` “Status: DEPLOYED”.
37. Transport 9g/9h “BLOCKED” (`FEATURE_LEDGER.md`) vs “COMPLETE” (`STATE.md` Gate Status).
38. Factory recipes “still deferred” (`FEATURE_LEDGER.md`) vs “PORTED in slice 12” (`PORT_PLAN.md`).
39. `STATE.md` “Full 464-class API delta | NOT STARTED” vs `API_DELTA.md` “Every item is now ported … client-verified”.
40. Java requirement “11” (`BuildCraft-1.5.2\README.md`) vs port “JDK Temurin 1.8.0_492” (`STATE.md`).
41. Slice 7 “user re-test pending” (`SLICE7_ENGINE_INVESTIGATION.md`) vs “client-verified after fixes 1-4” (`PORT_PLAN.md`/`STATE.md`).

### 7.8 JEI

42. Brewing `getRecipes()` absent (`FEATURE_LEDGER.md` F15) vs present (“1.8.9 registry HAS getRecipes”, `PORTING_LOG.md` S5).
43. “Zero javac warnings” (`STATE.md`) vs “deprecation/unchecked notes” (`PORTING_LOG.md`).
44. All rows “untested” (`TEST_MATRIX.md`) vs “client-verified by user” (`FEATURE_LEDGER.md`).
45. AT “6 entries” (`STATE.md`/`FEATURE_LEDGER.md`) vs 7 rules in `jei_at.cfg` + “Loaded 7 rules” (server log).
46. “NO observed behavioral reference” (`ASSUMPTIONS.md`) vs “Client: user-tested, works fine” (`PORTING_LOG.md`).
47. “100% implemented” (`PORT_PLAN.md`) vs “Slice 7 (excluded) … MP transfer/cheat paths UNVERIFIED” (`PORTING_LOG.md`).

### 7.9 Extra Utilities

48. M12/M13 verification three-way conflict: “All user-verified” (`PORTING_STATUS.md` line 4) vs “committed, unverified” (`FEATURES.md`) vs “In-game verification PENDING” (`PORTING_LOG.md` M12/M13 Tests).
49. Remaining count “~450” vs “~430” (actual 527 `.java`).
50. M3 shading “CLOSED as environmental” vs “User rejected the ‘no defect’ verdict”.
51. Drum roll 0 (fix round 12) vs 170 (round 13 / `RENDERING.md`).
52. Spike `getRenderType -1` vs `3`.
53. Network “first and only use” vs “second use”.

### 7.10 Baubles / Friendly Chests

54. Baubles “PORT DONE” vs `PORTING_LOG.md` “AWAITING USER TEST”; `ARCHITECTURE.md` “provably never fires” vs `PORTING_LOG.md` “asymmetry is unresolved”.
55. Friendly Chests “awaiting user runtime test” vs “ALL CHECKS PASSED” in one file; “Next action” `1.8.9(6)` vs test instance `1.8.9(9)`; `ARCHITECTURE.md` §5 “NOT yet implemented” vs `PORT_STATUS.md` implemented.

### 7.11 OpenBlocks

56. `ARCHITECTURE.md` `## Open` (lib wiring undecided) vs `## Decided` / `KNOWN_ISSUES.md` #1 “Closed 2026-09-12”.
57. `ARCHITECTURE.md` `## Open` (scaffold does not exist) vs `KNOWN_ISSUES.md` #2 “Scaffolded … builds”.
58. `PORT_STATUS.md` “no open problems” vs `KNOWN_ISSUES.md` #8 “FIXED … not user-verified”.
59. Hang Glider fix-loop 1 MRL `#inventory` theory vs fix-loop 4 “old theory is WRONG”.
60. Fan “rendering taken from OpenBlocks 1.8.X” vs “the historical 1.8 branches must NOT be consulted” (user-authorized exception).
61. Build against Forge 1722 vs runtime ground truth 2318.

### 7.12 offhand / 1.8.9fix / Tinkers / AE1 / brainstorming

62. offhand `PORTING_STATUS.md` “awaiting commit approval”/“No mixin code yet” vs `PORTING_LOG.md` “committed”/“all 6 mixins apply”.
63. 1.8.9fix “No ASM, no coremod” (`ARCHITECTURE.md`) vs CHANGELOG “held-item fixes are the documented coremod exception”; “1.0.0 (unreleased)” vs CHECKPOINTS “Deployed … Done”.
64. Tinkers feature status self-contradiction; Mantle Maven-vs-embedded contradiction (detail report).
65. AE1 1.8.9 README artifact (203 classes / 415 KB) vs STATE/PORTING_STATUS (213 / 441 KB); handoff hash `6C0444BD` vs `42D60FBD`.
66. brainstorming Horizon commit `0e5055d` vs `2f8e8b7`; 10 vs 11 crates; 14 vs 19 oracle harnesses; “worldgen bug-for-bug” vs “without implementation defects”.

**Cross-mod contradiction:** the *same mod name* is claimed by *two independent ports* with different sources and different repository authorities (Refined Storage A↔B; Thermal Classic A↔archive B; IC2 Classic 1.7.10↔1.10.2). No document reconciles which is authoritative.

---

## 8. Recommendations for the Next Consolidation Stage

> The following are **proposals only** (not verified solutions, not yet executed). This stage ends here.

### 8.1 Immediate (do first, low risk)

1. **Designate one authoritative status file per mod** (e.g. `STATUS.md`) and add `SUPERSEDED — see …` banners to all others. Do not delete anything. Priority: BuildCraft, IC2 Classic, Refined Storage B, DartCraft, Mekanism, OpenBlocks.
2. **Adopt a single status vocabulary** with the verification labels from §0.2 (`ASSERTED` / `BUILD-EVIDENCED` / `SERVER-EVIDENCED` / `USER-ATTESTED`) and require an evidence link per claim.
3. **Build an evidence index** (`EVIDENCE.md` per mod) and a validator that fails on dangling evidence paths (several already dangle; see §6.1 #2).
4. **Label the archive trees** (`archive\ic2 classic\`, `archive\thermal series\`, etc.) as frozen historical snapshots in a top-level index.
5. **Reconcile the competing ports** by recording, in one place, which source/repo is authoritative and why; do not merge code yet.

### 8.2 Knowledge consolidation (stage 2 target)

6. **Create framework knowledge modules**, each fed by cited per-mod sources, without copying mod-specific narrative:
   - `KNOWLEDGE/18_MODELS.md` (JSON models, blockstates, `display`, bake pipeline, `ISmartBlockModel`, stitching, atlas limits).
   - `KNOWLEDGE/18_RENDERING.md` (`GlStateManager`, TESR vs baked, render types, `builtin/entity`, quads).
   - `KNOWLEDGE/18_REGISTRIES.md` (`@ObjectHolder`, static `<clinit>`, side leakage, `register` semantics, lang case).
   - `KNOWLEDGE/18_NETWORKING.md` (`SimpleNetworkWrapper`, `addScheduledTask`, side separation).
   - `KNOWLEDGE/FORGE_APIS.md` (ATs, mixins, capabilities, MCMultiPart, reobf/SRG).
   - `KNOWLEDGE/VERSION_DELTAS.md` (1.5.2/1.6.4/1.7.10/1.9/1.10.2/1.11.2/1.12.2 → 1.8.9).
   - `KNOWLEDGE/TOOLCHAIN.md` (FG 2.1 / Gradle 2.7 / JDK 8 / Forge 2318 / stable_22 / offline build / shared decompiled tree).
7. **Record repeated problems/solutions as a framework “trap registry”**, each entry citing the ≥2 mods where it recurred (source data in §5).

### 8.3 Verification consolidation (stage 3 target)

8. **Close the verification gap**: enumerate every `USER-ATTESTED`/`CONTESTED` completion and run reproducible client/server checks; JEI, Extra Utilities M12/M13, Refined Storage A, Baubles, Friendly Chests, OpenBlocks #8, IC2 M12, AE1 slices 4/5, Tinkers.
9. **Resolve the dangling-evidence and count discrepancies** (§6) by regenerating the referenced artifacts or amending the docs.
10. **Create a per-mod bug register** and move reopened items (DartCraft #9, OpenBlocks #8, IC2 1.10.2 hotfixes, Extra Utilities M12/M13) into it.
11. **Run every mod’s dedicated-server smoke** where missing.

### 8.4 Governance / compliance

12. **License & permission audit before any distribution or merge**: Friendly Chests (Mod Permissions License), Baubles (no LICENSE), Extra Utilities (none found), AE1 (“Not stated”), plus attribution for embedded APIs (RedstoneFlux, MCMultiPart, Mantle, StorageDrawers API).
13. **Centralise provenance**: upstream version + decompiled-tree provenance (`drum-port-1.8.9`) + toolchain per mod, in machine-readable form.

### 8.5 Explicit non-actions for this stage

- **Do not** merge, rewrite, delete, rename, or modify existing docs or code.
- **Do not** resolve contradictions programmatically.
- **Do not** assume any “complete” claim is true.
- **Do not** transfer a solution from one mod to another without independent verification.

---

## Appendix A — Per-mod detail reports (`staging/_audit/`)

All authored during this audit (read-only with respect to source docs). Each contains sections A–Q with exact path/heading citations.

| Report | Covers |
|---|---|
| `actually-additions.md` | Actually Additions (all 3 sub-trees) |
| `ae1-189.md` | AE1 1.8.9 port + AE1 1.7.10 + 1.5.2 reference + AE2 lineage |
| `baubles-friendlychests.md` | Baubles 1.8.9 + Friendly Chests 1.8.9 (with cross-mod notes) |
| `brainstorming.md` | Rust 1.8.9 reimplementation (worldgen/oracle/performance) |
| `buildcraft.md` | BuildCraft 3.7.4 1.5.2 → 1.8.9 |
| `dartcraft.md` | DartCraft 1.5.2 → 1.8.9 |
| `extrautilities.md` | Extra Utilities 1.7.10 → 1.8.9 |
| `ic2-classic.md` | IC2 Classic 1.7.10 line + 1.10.2 line |
| `jei.md` | JEI 1.10.2 → 1.8.9 |
| `lp-tinkers-ae1.md` | Logistics Pipes plan, Tinkers’ Construct backport, AE1 1.7.10 |
| `mekanism.md` | Mekanism 1.7.10 → 1.8.9 |
| `offhand-189fix.md` | offhand 1.9→1.8.9 + 1.8.9fix (Legacy Fixer) |
| `openblocks.md` | OpenBlocks 1.12.2 → 1.8.9 |
| `refined-storage.md` | Refined Storage Tree A (0.7.19/1.9.4) + Tree B (1.4.21/1.11.2) |
| `thermal-expansion.md` | Thermal Expansion Classic (1.5.2) + Thermal Series (1.7.10) |
| `_HARVEST_crosscut.md` | Consolidated §P (contradictions) + §Q (outdated) from all reports |

## Appendix B — Archive / duplicate map (MD5-verified)

| Archive location | Relationship | Divergence |
|---|---|---|
| `archive\ic2 classic\` | Snapshot of `ic2 classic\` | Live is newer: `PORTING_LOG.md` (+4,739 B / +70 ln), `KNOWN_ISSUES.md` (+780 B / +11 ln); all other docs byte-identical |
| `archive\thermal series\` | **Independent** 1.7.10-based port (Copy B), NOT a duplicate of `thermal expansion classic\` (Copy A, 1.5.2-based) | different upstream/version/status |
| `mekanism\Mekanism-1.7.10\docs\Development.md` | Duplicate of 1.8.9 copy | both stale (1.7.10 text) |
| `archive\thermal series\CoFHCore/ThermalExpansion/ThermalFoundation-1.7.10\README.md` | 3 identical copies | — |
| `refined storage\{1.8.9,1.9.4}\LICENSE.md` | identical | — |
| `archive\ae2\{1.7.10,1.8.9-rv3}\CONTRIBUTING.md` | identical | — |

## Appendix C — Out-of-scope / supplementary projects (audited anyway)

`offhand`, `1.8.9fix`, `lp`, `tinkers construct`, `ae1\port-1.7.10`, `archive\Applied Energistics 1\AE-1.8.9`, `archive\ae2`, `brainstorming` — see Appendix A reports. Others present but not porting docs: `mcp931`, decompiled references, `Sophisticated Mods` (1.19), `tom storage` (1.16), `create`, `carpentersblocks`, `JEI_NEIFIED`, `1.8.9fix` runtime, `RedstoneFlux-API-1.8-master`.

## Appendix D — Cross-mod unverified-assumption register (highlights)

1. “Port complete” claims not backed by a client log: Refined Storage A/CONTESTED rows; Baubles; Friendly Chests; Extra Utilities M12/M13; OpenBlocks #8.
2. Capability API “UNVERIFIED” (Refined Storage B `STATE.md` Top-5 risks #1) vs `API_DELTA.md` “No P0/P1 API unmapped”.
3. Friendly Chests `ARCHITECTURE.md` §4 “INFERRED (strong)”; `correctFacing`/`shouldRefresh`/client `StateMap` open.
4. Mekanism `RISK-1` `PartSidedPipe`/`Gas`/`InfuseType` client-only members “monitoring”.
5. JEI all 11 `ASSUMPTIONS.md` items + “no observed 1.10.2 baseline”.
6. Thermal `TEST_MATRIX.md` references absent evidence scripts/logs.
7. AE1 evidence files listed but absent; 1.7.10 `ASSUMPTIONS.md` §6 calls the 1.8.9 project “analysis aid; not authoritative”.
8. Extra Utilities `DEPENDENCIES.md` line 30 “No Baubles/EE3/TCon/Thaumcraft shims” predates later RF embed.
9. Actually Additions permission basis provisional; no 1.11.2 runtime baseline.
10. brainstorming: no registered deviations, oracle not run (audit read prose only).

## Appendix E — Outdated / deprecated document register (highlights)

- **Refined Storage:** `refined storage\refined storage 1.8.9\ARCHITECTURE.md`; `refined storage porting project\PORTING\{PORT_PLAN,ASSUMPTIONS,FEATURE_LEDGER,RENDERING,STATE}.md`, `errlist.txt`.
- **DartCraft:** `PORTING_STATUS.md` header; `M11_FEASIBILITY.md`; `M12_FEASIBILITY.md`; `M08_FEASIBILITY.md`; `SOURCE_MAP.md` M01–M04 headers; `KNOWN_ISSUES.md` #5.
- **IC2 Classic:** `M04_RECOVERY.md`; `M04_CABLE_BAKED_MODEL_FEASIBILITY.md`; `HANDOFF.md` (SUPERSEDED banners); `PORTING_STATUS.md`; `FINAL_REPORT.md` (placeholder); stale MCP/SRG notes.
- **Actually Additions:** `PORTING_STATUS.md`, `FINAL_REPORT.md`, `STATE.md`, `SLICE.md`, revoked `ASSUMPTIONS.md` naming section, `updateVersion.txt`.
- **Thermal:** Copy A `STATE.md`/`API_DELTA.md`/`FEATURE_LEDGER.md`/`PORTING_LOG.md S1-D1/S1-D4`/`PORT_PLAN.md`; Copy B `PORTING_STATUS.md §4`/`ARCHITECTURE.md`/`FEATURES.md`/`SESSION_HANDOFF.md`/`DEPENDENCIES.md`/`FIX_SUMMARY.md`.
- **Mekanism:** `TEST_MATRIX.md` asset-linter row; `FEATURE_LEDGER.md` A24; `Mekanism-1.8.9\docs\Development.md`; `PORTING_STATUS.md` “4 P0”; `STATE.md` header; forum links; superseded deploy hashes.
- **BuildCraft:** `FINAL_REPORT.md`; `PORT_PLAN.md` post-release; `TEST_MATRIX.md` slice-13 rows; `FEATURE_LEDGER.md` backlog; `STATE.md` “Next Move”/“NOT STARTED”; `HANDOFF.md`; `SLICE*` status headers; `BuildCraft-1.5.2\README.md`.
- **JEI:** `TEST_MATRIX.md` table; `PORT_PLAN.md` slices; `API_DELTA.md §D`; `FEATURE_LEDGER.md` F15/verify notes; Phase-0 scaffold logs (`runClient.log`/`runServer.log`); `mcmod.info` placeholders.
- **Extra Utilities:** `RENDERING.md` title + `## Unstable line (M12)`; M3/M3b/M3d superseded; M7–M9 candidate menus; `ARCHITECTURE.md` “2034-line target”; `DEPENDENCIES.md`.
- **Baubles / Friendly Chests / OpenBlocks / offhand / 1.8.9fix / brainstorming / AE1 / Tinkers / LP:** per Appendix A reports §Q.

---

*End of Stage 0 audit. No consolidation performed. All original documents preserved. The only new artifacts are this file and `staging/_audit/*`.*
