# TESTING — Actually Additions

> Labels per `docs/core/VALIDATION_AND_TESTING.md` §2. Status claims are kept separate from verification.

## Build results
- `evidence/build-2318-baseline.log` — ends `BUILD SUCCESSFUL` (24.008 s). `BUILD_VERIFIED`.
- `evidence/build-last.log` — ends `BUILD SUCCESSFUL` (43.521 s). `BUILD_VERIFIED`.
- `evidence/reobf-javap-sample.txt` — dev names present for `TileEntityBase`/`BlockBase`/`Util`/`PacketHandler`/`ActuallyAdditions`; `reobf-javap-last.txt` also lists `InitBlocks`. `BUILD_VERIFIED`.
- Asset lint (`evidence/asset-lint-baseline.txt`) — "blockstates: 71   item models: 308   model files: 495"; "== 0 error(s), 0 warning(s) =="; **93 orphan textures** recorded (`MODEL-016`).
- Artifact (`evidence/artifact-last.txt`) — `ActuallyAdditions-1.8.9-r31.jar`, size 1,954,624, sha256 `91725945…27091`, 1025 assets. Baseline jar hash `CAA85F…7B0` (`jar-hash-baseline.txt`).

## Runtime testing (client/server)
- **Client: `UNVERIFIED`.** No agent-run client test exists in the corpus (`docs/core/VALIDATION_AND_TESTING.md` §2); `STATE.md` gate 0c is "**N/A by instruction**"; `SLICE.md` says "awaiting client test"; `PORTING_LOG.md` slice entries say "Client visual check pending" / "NOT yet verified in-game". Copy/GUI/interaction behaviour (auto-split button, laser visuals, crate) is therefore `UNVERIFIED` (the ceiling for a client result would be `USER_ATTESTED`).

## Dedicated server testing
- `evidence/smoke-server-result.txt` — jar `ActuallyAdditions-1.8.9-r27.jar`; "server ready : True"; exit code 0; "blocks sent : 70 (acknowledged 11)"; "items sent : 308 (acknowledged 181)"; "server ERROR : 0"; "client-class : 0"; "suspect lines: 1" (a "Can't keep up!" warning). `SERVER_VERIFIED` for **r27 only**.
- `PORTING_LOG.md` §M0 also records "70/71 blockstates and all 308 item models resolve, no `net.minecraft.client.*` access, zero server-thread errors."
- **No smoke result was found for r28–r31** (audit §J). Harness notes: only chunk (0,0) reliably loads; the console command queue is rate-limited; `Done (...)` is localised, so the readiness regex must accept `,` (`PORTING_LOG.md` §M0).

## Regression tests
- `TEST_MATRIX.md` defines the procedures: **AUTO** (`PORTING/tools/*`), **MANUAL-CLIENT** (Prism `1.8.9(1)`), **OBSERVED** (read `fml-client-latest.log`). Rule (line 7): "A client row is only ever marked `VERIFIED-CLIENT` after a user report. `AUTO` never implies it." Per-milestone rows M0–M9 with pass conditions.
- At the audited state **no client row is verified**; only AUTO/build/server rows have evidence.

## Known testing gaps
- No client test for any slice (r28–r31) — `UNVERIFIED`.
- No dedicated-server smoke for r28–r31 (only r27 has evidence).
- `ENERGY-006` (clamp-on-load ordering) is a design commitment, not runtime-tested.
- Laser `RenderWorldLastEvent` visuals untested (`UQ-RENDER-7`).
- `FINAL_REPORT.md` cites `evidence/smoke-server-last.log`, which is absent (CONFLICT-004).
- M7 worldgen has no tests (not started; `WORLDGEN-018`).
- The 93 orphan textures are not gated by any test.

References: `docs/core/VALIDATION_AND_TESTING.md` §2/§5/§7; `docs/subsystems/RENDERING.md` §5; `staging/07_DOCUMENTATION_CONFLICTS.md` §1.1.
