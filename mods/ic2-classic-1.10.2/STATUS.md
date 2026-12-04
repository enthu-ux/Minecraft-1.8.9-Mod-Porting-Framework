# STATUS — IC2 Classic (1.10.2 line)

- **Original Minecraft version:** 1.10.2 (`porting ic2c to 1.8.9 project\PORTING\STATE.md` §Mission: "Faithful backport of **IC2 Classic 1.10.2 (v2.6.800)**"; `ASSUMPTIONS.md` A-03).
- **Target Minecraft version:** 1.8.9.
- **Upstream source version:** IC2 Classic **v2.6.800**; 1389 `.java` files (`ic2 classic 1.10.2 deompiled\DEOBFUSCATION.md` §Result). `@Mod(version="2.6.800", acceptedMinecraftVersions="[1.10.2]")`; `meta.version="2.2.999"` is an upstream metadata quirk left as-is (`ASSUMPTIONS.md` A-03).
- **Source location (path/jar/commit):** `porting ic2c to 1.8.9 project\` (docs under `...\PORTING\`); decompiled reference `...\ic2 classic 1.10.2 deompiled\` (folder name misspelled "deompiled"; 1389 `.java`). Ported jar name recorded `2.6.800-1.8.9` (`PORTING_LOG.md` §P0).
- **Target baseline:** MC 1.8.9 / Forge 11.15.1.2318 / MCP `stable_22` / JDK 8 / FG 2.1 / Gradle 2.7 (`STATE.md` §Mission; `docs\core\TARGET_ENVIRONMENT.md` §2).
- **Current port status (as documented):** Phase 0–3 complete. Phase 4 — Slice 1 DONE; Milestone 2 DONE; L-024a (crops) CLIENT-VERIFIED and closed. Explicit stop: "Do NOT start the next slice until the user approves" (`PORTING_STATUS.md` lines 3, 41).
- **Documented milestone/phase:** Phase 4 (implementation), driven by **15 ordered vertical slices** (`PORT_PLAN.md`) and a 1389-file ledger (`FEATURE_LEDGER.md`).
- **Completed milestones:** P0 legal/toolchain/client-menu ✅; P1 inventory ✅ ("1389/1389 files assigned"); P2 API delta ✅; P3 plan ✅; then every Slice gate ✅ through L-024a incl. crop hotfixes (`STATE.md` §Gate status). Most-recent passed gate: hotfix cycle crops + quantum-boots fall (2026-11-28), "ALL FIXED + CLIENT-VERIFIED".
- **Current milestone:** next approved slice not yet started (user approval gate); crop remainder L-024b/L-024c outstanding.
- **Remaining work:** `L-024b/L-024c` (crop machines / Cropnalyzer / tea-coffee-mug); machine sub-slices `L-021d…`; tools/armour remainder `L-041c`/`L-031c`; MV/HV + advanced machines (not started); personal/trade/teleporters (not started); misc blocks (not started); terraformer blueprints (not started); JEI/Waila/TOP/Baubles integration (not started). Slices 6–15 partially/not started (`PORTING_STATUS.md` lines 41–44; `FEATURES.md`; `PORT_PLAN.md`).
- **Known blockers:** `FINAL_REPORT.md` is a placeholder ("Completed at Phase 7"); the slice-by-slice user-approval gate blocks further work. No hard blockers listed (`PORTING_STATUS.md` §Known bugs "none open" — contradicted by pending hotfixes, below).
- **Verification level of the above:** `BUILD_VERIFIED` + `SERVER_VERIFIED` + largely `USER_ATTESTED` (client-verified slices) with some hotfixes `PARTIALLY_VERIFIED` (server-verified, client re-test pending). Labels per `docs\core\VALIDATION_AND_TESTING.md` §2.
- **Evidence summary (paths/record IDs):** audit `staging\_audit\ic2-classic.md` §A.2/§B.2/§C.2/§D.2/§E.2/§J.2; `...\PORTING\evidence\` — `audit_decl.txt`, `audit_methods.txt`, `slice1a_artifact.txt`, `slice1b_lang_artifact.txt`, `slice1b_ores_artifact.txt`, `source_inventory.txt` (1389-file inventory), `phase0_build.log`, `smoke_server_console.log`, `reloadtest_phase1.log`, `reloadtest_phase2.log`. Extraction records: `REG-006`, `REG-016`, `TE-020`, `API-009`, `API-012`/`NET-005`/`GUI-005`, `API-015`/`TE-008`, `RENDER-001`/`RENDER-011`, `RENDER-004`, `MODEL-007`, `BUILD-002`…`BUILD-007`, `BUILD-011`, `BUILD-016`, `BUILD-017`, `ENERGY-002`. (Three texture PNGs are explicitly `NOISE` — `staging\00_DOCUMENTATION_INVENTORY.md` §A.2.)
- **Last updated (from source docs):** source tree events through 2026-11-28 + hotfixes; `PORTING_LOG.md` is the largest doc (261 KB). Audit dated 2026-12-04.
- **Contradictions in status (link conflicts — NOT resolved here):**
  - Rendering core: `...\PORTING\FEATURES.md` "Rendering core ... done (Slice 1a, client-verified)" vs `TEST_MATRIX.md` "L-010 ... todo / L-011 ... todo" (CONFLICT-041).
  - L-000 scaffold: `FEATURE_LEDGER.md` "L-000 ... todo" vs `PORTING_STATUS.md`/`STATE.md` "Slice 1 DONE" (CONFLICT-042).
  - "Known bugs: none open" vs `scripts\MANUAL_CLIENT_TEST.md` hotfixes "awaiting client re-test" (CONFLICT-043).
  - Cross-project TESR: `ic2 classic\RENDERING_MIGRATION.md` "zero `bindTileEntitySpecialRenderer` calls" vs `...\PORTING\RENDERING.md` "machines ... TESR" (CONFLICT-009).
  - Full catalogue: `staging\07_DOCUMENTATION_CONFLICTS.md` CONFLICT-041/042/043 + §1.6.

> This is the **1.10.2** port. The independent **1.7.10** port is documented separately at `mods\ic2-classic\`. The two are parallel, not duplicates (`staging\_audit\ic2-classic.md` framing).
