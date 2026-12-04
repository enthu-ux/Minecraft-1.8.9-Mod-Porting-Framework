# TESTING — BuildCraft

Source of record: audit `staging\_audit\buildcraft.md` §D/§J/§O, `staging\extractions\01_build_toolchain_reobf.md`, and the port docs `BuildCraft porting\BuildCraft-1.8.9\PORTING\{FINAL_REPORT,TEST_MATRIX,STATE,evidence\*}.md`. **Status and verification are kept separate** per `docs\core\VALIDATION_AND_TESTING.md` §2. Labels: `BUILD_VERIFIED` / `SERVER_VERIFIED` / `USER_ATTESTED` / `UNVERIFIED`. No agent-run client test exists (`staging\00` §3). `NOT STATED` where absent.

## Build results
- Every slice compiled offline; the audit quotes `gradlew build --offline` and an explicit `reobfJar` per slice, with SRG spot-checked by `javap` (`FINAL_REPORT.md` "4. Verification"; `HANDOFF.md` "Hard constraints"; audit §J).
- **Explicit reobf is required** — FG 2.1 `:reobfJar` inside `gradlew build` can silently no-op, and `runServer`/`runClient` rewrite `build/libs` unmapped (`BUILD-002`/`BUILD-003`/`BUILD-004`); the gate is MCP-name **absence** plus a present mapped call, scanned twice (`BUILD-005`/`BUILD-006`). The inherited-call limitation (call via `super`/MC-typed reference, verify with `javap`) is `BUILD-010`.
- **No bare `gradlew clean`** — generated sources are preserved; only stale output subdirs are deleted (`PORT_PLAN.md`; `BUILD-008`).
- **Artifacts of record** (`STATE.md`; `FINAL_REPORT.md` "7. Artifact and deployment"; audit §B/§D):
  - release `build/libs/buildcraft-1.8.9-3.7.4.jar` — 1,079,340 B, SHA256 `9E3DA0A488362A32C357BFD46185F60754B345FFCDB2B00463B78FA4323CADC5` — **stale**: superseded by slices 13/14.
  - slice 12 client-verified `8BE057EA…` (1,079,210 B).
  - slice 13 `51D1009B…` (1,079,793 B) — "superseding the Phase 8 jar".
  - slice 14 `F17D08D6…` (1,080,438 B) — "superseding the slice-13 jar".
- Verification label for builds: `BUILD_VERIFIED` (compile + reobf gate). Jar hashes are `BUILD_VERIFIED` receipts.

## Runtime testing (client/server)
- **Client:** user-supplied only. "Client visuals are verified by the user, not by an automated `runClient` (prohibited)" (`FINAL_REPORT.md` "8. Known issues"; audit §J). Each slice is reported "CLOSED / CLIENT-VERIFIED" per a dated user quote (`STATE.md` "Gate Status"); rendering fixes (fluid sides, pipe flicker, gate keys, silicon BOM, builders/factory models) were deployed and user-tested (audit §F.2). Label: `USER_ATTESTED`, with `A16`: "A failed client-side check cannot be distinguished from an untested feature; the ledger remains `UNVERIFIED` until the user reports" (`ASSUMPTIONS.md` A16).
- **Server (per slice):** start/end `runServer` smoke for server-affecting changes; client-only fixes were deployed without a server smoke, and a fix that could affect the server was re-smoked (`FINAL_REPORT.md` "3. Method"; audit §J). Label: `SERVER_VERIFIED`.
- **Deploy discipline:** deploy the verified jar to the single verified Prism instance before smoke; no Gradle task between hash verification and copy; assert the Prism copy hash equals the built hash (`BUILD-011`/`BUILD-016`; `docs\core\VALIDATION_AND_TESTING.md` §4). Caveat: `runServer` overwrites `build/libs` (`STATE.md` "Known Constraints"; audit §H.2).

## Dedicated server testing
- **Phase 8 regression smoke — PASS:** 49 blocks placed, both `testforblock` assertions found, 19 tiles read back after restart (`evidence/phase8_regression_summary.txt`; audit §J).
- Server smokes report `Done`, `SawError false`, exit 0 (`evidence/phase8_regression_summary.txt`).
- **Harness gotchas recorded:** `/setblock`/`/fill` only work in loaded chunks; spawn at `-549,4,-803`; `/setblock` rejects quoted/bracketed NBT keys; `/testforblock` needs a metadata value before a tag (`evidence/phase8_regression_summary.txt`; `evidence/slice9e_gate_wire_smoke_summary.txt` "Notes / harness gotchas"; `API_DELTA.md` slice 9f note 1; audit §J).
- Dev-environment log noise (FML binary-patch/signature ERROR lines) is whitelisted, not a failure (`FINAL_REPORT.md` "8. Known issues"; `BUILD-017`).

## Regression tests
- **Phase 8 static audits — PASS:** config, language (one defect fixed — duplicate lang keys), registry/recipes, NBT (`evidence/phase8_audit.txt`; audit §J).
- **Global non-regression G1–G10 — PASS** (`TEST_MATRIX.md` "Global Non-Regression"; audit §J).
- Per-slice smoke summaries and closure files exist under `evidence\` (e.g. `slice7_server_smoke_summary.txt`, `slice9gh_closure.txt`, `slice10_closure.txt`, `slice11_closure.txt`, `slice12_frame_pipe_style_summary.txt`) (audit §A.2).
- **Slice 9d power-overload state** was "not exercised server-side" (`SLICE9D...` "Implementation result"; audit §F.3).

## Known testing gaps
- **No automated client regression** — client behaviour is `USER_ATTESTED` only; no `runClient` in the corpus (audit §E/§J/§O; `staging\00` §3).
- **Slice 13 rows stale:** `TEST_MATRIX.md` "## Slice 13 … (OPEN)" has `S13-D1` Deployment = DEFERRED and `S13-C1` Client test = DEFERRED, contradicted by the 2026-11-15 deployment entries (`staging\07` CONFLICT-046; audit §E/§Q).
- **Slice 14 has no `TEST_MATRIX.md` rows** (`NOT STATED`) (audit §E/§Q).
- **LP claim level:** the LogisticsPipes tree is plan/verification-only; LP-hook statements are documentation-level, not BUILD_VERIFIED for LP (`staging\extractions\07_tileentity_worlddata.md` TE-007 limitations).
- **Legacy read paths untested:** tank/pump/quarry/auto-workbench legacy 1.5.2 read paths were not tested against a pre-port 1.5.2 world (`evidence/phase8_audit.txt` §4; audit §O).
- **Legacy fluid NBT approximation** not exact (`SLICE7...` risk 4; audit §O).
- **Harness/results not independently re-run by the audit** — smoke logs and user tests are quoted from the documents (audit §J "Not independently verified in this audit").
- **API-delta completeness is contested** and therefore the test surface cannot be considered closed (`staging\07` CONFLICT-050; audit §P.7).
