# TESTING — Applied Energistics 1 (AE1), 1.6.4 → 1.7.10

> Target is 1.7.10. Server tests are scripted and evidenced; client tests are `WAITING-USER`.
> A server test never implies a client pass (`TEST_MATRIX.md` line 3).

## Build results
- Offline scaffold builds green; `BUILD SUCCESSFUL` in `evidence\phase0_build.txt`, `slice2_build5.txt`, `slice3_build1.txt`, with the recurring ForgeGradle **404** (`--offline` fetches `1.7.10.json`) — audit §J.
- **Label:** `BUILD_VERIFIED`.

## Runtime testing (client/server)
Methods: M-BUILD, M-ART, M-SMOKE, M-REG, M-WORLD, M-NBT, M-BEHAV, M-PACKET, M-LOG, M-ASSET, M-CLIENT (`TEST_MATRIX.md` §Methods, lines 9–21).

Server smoke results (evidence files; audit §J):
- **Slice 1:** initially FAIL (`smoke-20261204-155202/155836/160130.txt`) then **PASS** (`smoke-20261204-160313.txt`, failures 0).
- **Slice 2:** `slice2_artifact.txt` classes=38, sha `d0a1faa7…`; `slice2_assetlint.txt` "asset checks: 239 / ASSET LINT: PASS"; smoke **PASS** `smoke-20261204-164108.txt`.
- **Slice 3:** `slice3_artifact.txt` classes=54, sha `d229f08f…`; smoke **PASS** `smoke-20261204-165756.txt` (failures 0).
- **Post-fix smoke PASS** `smoke-20261204-170402.txt` (sha `d56e03a7…`).

**Label:** `SERVER_VERIFIED` for slices 1–3.

## Dedicated server testing
- Scripted dedicated-server smokes used throughout (see above). Phase 0 dedicated smoke PASS 2 runs, same world (`STATE.md` §Phase gate line 10).
- **Evidence drift:** `TEST_MATRIX.md`/`FINAL_REPORT.md` cite `slice2_smoke.txt`/`slice3_smoke.txt` and other absent files (`staging/07` **CONFLICT-169**).

## Regression tests
- `M-WORLD`/`M-BEHAV` in slice 1/2 were **NOT-RUN (no chunk loaded without a player; probe deferred)** (`TEST_MATRIX.md` §Slice 1/2 status; audit §J).
- No formal regression suite recorded beyond the per-slice smoke + asset lint.

## Known testing gaps
- **Client verification** of every slice: `WAITING-USER` (`TEST_MATRIX.md` §Client-only checklist lines 91–99; audit §O). No agent client test.
- `API_DELTA.md` §J "per-slice sweep status" is out of date (marks slices 2/3 NOT STARTED).
- Dangling evidence references (CONFLICT-169).
- 504/547 ledger rows `NOT-STARTED` → untested.

## Framework reference
Labeling and ritual per `docs/core/VALIDATION_AND_TESTING.md`; evidence IDs `BUILD-016`, `BUILD-020`; `staging/07` §1.20.
